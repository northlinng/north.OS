// Песочница в прямом смысле: сыпь песок, лей воду, строй стенки.
pragma ComponentBehavior: Bound

import QtQuick
import qs.services

Column {
    id: root

    property bool running: true

    readonly property real wide: parent?.width ?? 0
    readonly property int cell: 5
    readonly property int cols: Math.floor(wide / cell)
    readonly property int rows: 40
    // 0 пусто, 1-3 песок трёх цветов, 4 вода, 5 камень
    property var grid: []
    property string tool: "sand"
    property bool busy: false
    property int hue: 0

    function reset(): void {
        grid = new Array(cols * rows).fill(0);
        busy = false;
        board.requestPaint();
    }

    function pour(px: real, py: real): void {
        if (grid.length !== cols * rows)
            return;
        const cx = Math.floor(px / cell), cy = Math.floor(py / cell);
        if (tool === "sand")
            hue++;
        for (let dy = -2; dy <= 2; dy++)
            for (let dx = -2; dx <= 2; dx++) {
                const x = cx + dx, y = cy + dy;
                if (x < 0 || y < 0 || x >= cols || y >= rows || dx * dx + dy * dy > 5)
                    continue;
                const i = y * cols + x;
                if (tool === "erase")
                    grid[i] = 0;
                else if (tool === "stone")
                    grid[i] = 5;
                else if (grid[i] === 0 && Math.random() < 0.6)
                    grid[i] = tool === "water" ? 4 : 1 + Math.floor(hue / 14) % 3;
            }
        busy = true;
        board.requestPaint();
    }

    function step(): void {
        const g = grid, w = cols;
        let moved = false;
        const flip = Math.random() < 0.5;
        for (let y = rows - 2; y >= 0; y--) {
            for (let n = 0; n < w; n++) {
                const x = flip ? n : w - 1 - n;
                const i = y * w + x;
                const v = g[i];
                if (v === 0 || v === 5)
                    continue;
                const sinks = j => g[j] === 0 || (v < 4 && g[j] === 4);
                const side = Math.random() < 0.5 ? -1 : 1;
                let to = -1;
                if (sinks(i + w))
                    to = i + w;
                else if (x + side >= 0 && x + side < w && sinks(i + w + side))
                    to = i + w + side;
                else if (x - side >= 0 && x - side < w && sinks(i + w - side))
                    to = i + w - side;
                else if (v === 4 && x + side >= 0 && x + side < w && g[i + side] === 0)
                    to = i + side;
                if (to >= 0) {
                    g[i] = g[to];
                    g[to] = v;
                    moved = true;
                }
            }
        }
        busy = moved;
        board.requestPaint();
    }

    spacing: 8

    onColsChanged: reset()
    Component.onCompleted: reset()

    Rectangle {
        width: root.cols * root.cell
        height: root.rows * root.cell
        radius: 10
        color: Qt.alpha(Colours.palette.m3onSurface, 0.07)

        Canvas {
            id: board

            anchors.fill: parent
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const paints = [null, Colours.palette.m3tertiary, Colours.palette.m3primary, Colours.palette.m3secondary, "#5aa9ff", Colours.palette.m3outline];
                for (let v = 1; v < paints.length; v++) {
                    ctx.fillStyle = paints[v];
                    ctx.beginPath();
                    for (let i = 0; i < root.grid.length; i++)
                        if (root.grid[i] === v)
                            ctx.rect(i % root.cols * root.cell, Math.floor(i / root.cols) * root.cell, root.cell, root.cell);
                    ctx.fill();
                }
            }
        }

        MouseArea {
            id: pen

            anchors.fill: parent
            cursorShape: Qt.CrossCursor
            preventStealing: true
            onPressed: e => root.pour(e.x, e.y)
        }

        Label {
            anchors.centerIn: parent
            visible: !root.busy && !root.grid.some(v => v)
            text: "зажми и сыпь"
            color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
        }
    }

    Timer {
        interval: 33
        repeat: true
        running: root.running && root.visible && (root.busy || pen.pressed)
        onTriggered: {
            if (pen.pressed)
                root.pour(pen.mouseX, pen.mouseY);
            root.step();
        }
    }

    Row {
        spacing: 6

        Repeater {
            model: [["sand", "песок"], ["water", "вода"], ["stone", "камень"], ["erase", "ластик"], ["clear", "смыть"]]

            Rectangle {
                id: chip

                required property var modelData
                readonly property bool active: root.tool === modelData[0]

                width: caption.implicitWidth + 18
                height: 28
                radius: 14
                color: active ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.09)

                Label {
                    id: caption

                    anchors.centerIn: parent
                    text: chip.modelData[1]
                    size: 12
                    bold: true
                    color: chip.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (chip.modelData[0] === "clear")
                            root.reset();
                        else
                            root.tool = chip.modelData[0];
                    }
                }
            }
        }
    }
}

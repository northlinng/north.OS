// Пупырка. Бесполезно и очень приятно.
pragma ComponentBehavior: Bound

import QtQuick
import qs.services
import qs.modules.northling

Column {
    id: root

    readonly property real wide: parent?.width ?? 0
    readonly property int count: 40
    property int remaining: count

    spacing: 8

    Grid {
        columns: 8
        spacing: 6

        Repeater {
            id: sheet

            model: root.count

            Item {
                id: bubble

                property bool popped: false

                width: (root.wide - 42) / 8
                height: width

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: Qt.alpha(Colours.palette.m3primary, bubble.popped ? 0.08 : 0.42)
                    border.width: 1.5
                    border.color: Qt.alpha(Colours.palette.m3primary, bubble.popped ? 0.3 : 0.9)
                    scale: bubble.popped ? 0.78 : 1

                    Behavior on scale {
                        SpringAnimation {
                            spring: 6
                            damping: 0.18
                        }
                    }

                    Rectangle {
                        visible: !bubble.popped
                        x: parent.width * 0.22
                        y: parent.height * 0.18
                        width: parent.width * 0.3
                        height: parent.height * 0.18
                        radius: height / 2
                        rotation: -35
                        color: Qt.alpha("white", 0.65)
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (bubble.popped)
                            return;
                        bubble.popped = true;
                        root.remaining--;
                        Store.patch({
                            popped: Store.popped + 1
                        });
                        if (root.remaining === 0)
                            refill.start();
                    }
                }

                function inflate(): void {
                    popped = false;
                }
            }
        }
    }
    Label {
        text: `лопнуто всего: ${Store.popped}${NorthConfig.phrases ? "  nya~" : ""}`
        color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
    }

    Timer {
        id: refill

        interval: 900
        onTriggered: {
            for (let i = 0; i < sheet.count; i++)
                (sheet.itemAt(i) as Item)?.inflate(); // qmllint disable missing-property
            root.remaining = root.count;
        }
    }
}

// «Минимализм»: ровный фон, мягкое пятно света за курсором, круг по клику.
import QtQuick
import qs.modules.northling

Scene {
    id: root

    readonly property color base: NorthConfig.color("background", "#101114")
    readonly property color accent: NorthConfig.color("primary", "#b7a6ff")
    readonly property color second: NorthConfig.color("secondary", "#9cc7d9")
    readonly property real power: NorthConfig.dark ? 0.24 : 0.34

    function press(x: real, y: real): void {
        ring.createObject(fx, {
            cx: x,
            cy: y,
            size: 220,
            "border.color": accent
        });
        ring.createObject(fx, {
            cx: x,
            cy: y,
            size: 130,
            delay: 110,
            "border.color": second
        });
    }

    Rectangle {
        anchors.fill: parent
        color: root.base
    }

    Glow {
        size: root.height * 0.95
        color: Qt.alpha(root.second, root.power * 0.55)
        x: root.width * 0.8 - size / 2 + Math.cos(root.time * 0.11) * root.width * 0.07
        y: root.height * 0.75 - size / 2 + Math.sin(root.time * 0.14) * root.height * 0.09
    }

    Glow {
        size: root.height * 0.8
        color: Qt.alpha(root.accent, root.power)
        x: root.sx - size / 2
        y: root.sy - size / 2
    }

    Item {
        id: fx

        anchors.fill: parent
    }

    Component {
        id: ring

        Ring {}
    }
}

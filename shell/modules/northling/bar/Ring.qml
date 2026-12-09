// Колечко с значком внутри: загрузка процессора, память, позиция в треке.
// Приём взят из панели end-4/dots-hyprland (GPL-3.0), код свой.
import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

Item {
    id: root

    property real value
    property alias icon: symbol.text
    property color tint: Colours.palette.m3primary
    property real shown: Math.max(0, Math.min(1, value || 0))

    implicitWidth: 26
    implicitHeight: 26

    Behavior on shown {
        NumberAnimation {
            duration: 500
            easing.type: Easing.OutCubic
        }
    }

    component Arc: ShapePath {
        property real sweep

        fillColor: "transparent"
        strokeWidth: 3
        capStyle: ShapePath.RoundCap

        PathAngleArc {
            centerX: root.width / 2
            centerY: root.height / 2
            radiusX: root.width / 2 - 2
            radiusY: root.height / 2 - 2
            startAngle: -90
            sweepAngle: sweep
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        Arc {
            sweep: 360
            strokeColor: Qt.alpha(root.tint, 0.22)
        }
        Arc {
            sweep: 360 * root.shown
            strokeColor: root.tint
        }
    }

    MaterialIcon {
        id: symbol

        anchors.centerIn: parent
        color: root.tint
        fill: 1
        scale: 0.78
    }
}

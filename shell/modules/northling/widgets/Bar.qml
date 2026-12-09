// Скруглённая полоска-индикатор.
import QtQuick
import qs.services

Rectangle {
    id: root

    property real value
    property color tint: Colours.palette.m3primary

    height: 6
    radius: height / 2
    color: Qt.alpha(tint, 0.18)

    Rectangle {
        width: Math.max(parent.height, parent.width * Math.max(0, Math.min(1, root.value)))
        height: parent.height
        radius: height / 2
        color: root.tint

        Behavior on width {
            NumberAnimation {
                duration: 600
                easing.type: Easing.OutCubic
            }
        }
    }
}

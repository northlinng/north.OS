// Расходящийся круг (клик, круги на воде).
import QtQuick

Rectangle {
    id: root

    property real cx
    property real cy
    property real size: 180
    property real squash: 1
    property int life: 900
    property int delay: 0
    property real d: 0

    x: cx - d / 2
    y: cy - d / 2
    width: d
    height: d
    radius: d / 2
    // сплющиваем целиком, чтобы получался эллипс, а не «таблетка»
    transform: Scale {
        origin.y: root.d / 2
        yScale: root.squash
    }
    color: "transparent"
    border.width: 2
    antialiasing: true
    opacity: 0

    SequentialAnimation {
        running: true
        onFinished: root.destroy()

        PauseAnimation {
            duration: root.delay
        }
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "d"
                from: 8
                to: root.size
                duration: root.life
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: root
                property: "opacity"
                from: 0.8
                to: 0
                duration: root.life
                easing.type: Easing.InQuad
            }
        }
    }
}

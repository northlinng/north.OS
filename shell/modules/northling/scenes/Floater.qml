// Всплывающая надпись или значок: появляется, поднимается и тает.
import QtQuick

Text {
    id: root

    property real rise: 120
    property real drift: 0
    property int life: 1400

    transformOrigin: Item.Center
    font.family: "Nunito"
    font.weight: Font.Bold
    renderType: Text.QtRendering

    ParallelAnimation {
        running: true
        onFinished: root.destroy()

        NumberAnimation {
            target: root
            property: "y"
            to: root.y - root.rise
            duration: root.life
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "x"
            to: root.x + root.drift
            duration: root.life
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            target: root
            property: "scale"
            from: 0.2
            to: 1
            duration: 380
            easing.type: Easing.OutBack
            easing.overshoot: 3
        }
        SequentialAnimation {
            PauseAnimation {
                duration: root.life * 0.55
            }
            NumberAnimation {
                target: root
                property: "opacity"
                to: 0
                duration: root.life * 0.45
            }
        }
    }
}

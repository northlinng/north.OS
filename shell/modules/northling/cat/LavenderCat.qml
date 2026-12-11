import QtQuick
import QtQuick.Shapes

// Маленький лавандовый котик для меню выключения. Нарисован кодом, дышит, моргает, виляет хвостом.
Item {
    id: root

    readonly property color fur: "#b9a7ff"
    readonly property color furDark: "#9886e6"
    readonly property color furLight: "#d9ceff"
    readonly property color ink: "#2a2150"

    implicitWidth: 80
    implicitHeight: 80

    Item {
        id: art

        width: 100
        height: 100
        scale: root.width / 100
        transformOrigin: Item.TopLeft

        // хвост
        Rectangle {
            id: tail

            x: 68
            y: 58
            width: 12
            height: 36
            radius: 6
            color: root.furDark
            transformOrigin: Item.Bottom

            SequentialAnimation on rotation {
                running: root.visible
                loops: Animation.Infinite
                NumberAnimation { to: 24; duration: 700; easing.type: Easing.InOutSine }
                NumberAnimation { to: -8; duration: 700; easing.type: Easing.InOutSine }
            }
        }

        // тело (дышит)
        Rectangle {
            id: body

            x: 26
            y: 54
            width: 48
            height: 40
            radius: 22
            color: root.fur
            transformOrigin: Item.Bottom

            SequentialAnimation on scale {
                running: root.visible
                loops: Animation.Infinite
                NumberAnimation { to: 1.04; duration: 1300; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1.0; duration: 1300; easing.type: Easing.InOutSine }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 12
                width: 24
                height: 24
                radius: 12
                color: root.furLight
            }
        }

        // лапки
        Rectangle { x: 32; y: 86; width: 14; height: 10; radius: 5; color: root.furLight }
        Rectangle { x: 54; y: 86; width: 14; height: 10; radius: 5; color: root.furLight }

        // голова (чуть покачивается)
        Item {
            id: head

            x: 18
            y: 18
            width: 64
            height: 52
            transformOrigin: Item.Bottom

            SequentialAnimation on rotation {
                running: root.visible
                loops: Animation.Infinite
                NumberAnimation { to: 3.5; duration: 1800; easing.type: Easing.InOutSine }
                NumberAnimation { to: -3.5; duration: 1800; easing.type: Easing.InOutSine }
            }

            // уши
            Shape {
                id: ears

                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: root.fur
                    strokeColor: "transparent"
                    startX: 4; startY: 20
                    PathLine { x: 8; y: -8 }
                    PathLine { x: 28; y: 8 }
                    PathLine { x: 4; y: 20 }
                }
                ShapePath {
                    fillColor: root.fur
                    strokeColor: "transparent"
                    startX: 60; startY: 20
                    PathLine { x: 56; y: -8 }
                    PathLine { x: 36; y: 8 }
                    PathLine { x: 60; y: 20 }
                }
                ShapePath {
                    fillColor: "#ffb8d4"
                    strokeColor: "transparent"
                    startX: 10; startY: 14
                    PathLine { x: 12; y: 0 }
                    PathLine { x: 22; y: 9 }
                    PathLine { x: 10; y: 14 }
                }
                ShapePath {
                    fillColor: "#ffb8d4"
                    strokeColor: "transparent"
                    startX: 54; startY: 14
                    PathLine { x: 52; y: 0 }
                    PathLine { x: 42; y: 9 }
                    PathLine { x: 54; y: 14 }
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: 24
                color: root.fur
            }

            // щёчки
            Rectangle { x: 6; y: 30; width: 11; height: 7; radius: 4; color: "#ff9fc4"; opacity: 0.55 }
            Rectangle { x: 47; y: 30; width: 11; height: 7; radius: 4; color: "#ff9fc4"; opacity: 0.55 }

            // глаза
            Rectangle {
                id: eyeL

                x: 17
                y: 20
                width: 8
                height: 12
                radius: 4
                color: root.ink
                transformOrigin: Item.Center
            }
            Rectangle {
                id: eyeR

                x: 39
                y: 20
                width: 8
                height: 12
                radius: 4
                color: root.ink
                transformOrigin: Item.Center
            }

            // моргание
            SequentialAnimation {
                running: root.visible
                loops: Animation.Infinite
                PauseAnimation { duration: 3200 }
                ParallelAnimation {
                    NumberAnimation { targets: [eyeL, eyeR]; property: "scale"; to: 0.1; duration: 90 }
                }
                ParallelAnimation {
                    NumberAnimation { targets: [eyeL, eyeR]; property: "scale"; to: 1; duration: 140; easing.type: Easing.OutBack }
                }
            }

            // носик и ротик «ω»
            Rectangle { x: 29; y: 31; width: 6; height: 4; radius: 2; color: "#ff8fb8" }
            Text {
                x: 24
                y: 33
                width: 16
                horizontalAlignment: Text.AlignHCenter
                text: "ω"
                color: root.ink
                font.pixelSize: 12
                font.bold: true
            }
        }
    }

    // подпрыгивает от щелчка
    MouseArea {
        anchors.fill: parent
        onClicked: hop.restart()
    }

    SequentialAnimation {
        id: hop

        NumberAnimation { target: art; property: "y"; to: -10; duration: 130; easing.type: Easing.OutQuad }
        NumberAnimation { target: art; property: "y"; to: 0; duration: 380; easing.type: Easing.OutBounce }
    }
}

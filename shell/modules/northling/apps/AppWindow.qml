// Каркас окна приложений north.OS: шапка с заголовком и закрытием + область содержимого.
import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

FloatingWindow {
    id: win

    property string heading
    property string icon: "apps"
    property alias headerExtra: extra.data
    default property alias body: bodyItem.data

    signal closeRequested

    title: heading
    color: Colours.palette.m3surface
    implicitWidth: 1000
    implicitHeight: 680
    minimumSize: Qt.size(640, 420)
    onClosed: closeRequested()

    Item {
        anchors.fill: parent
        opacity: win.visible ? 1 : 0
        scale: win.visible ? 1 : 0.97

        Behavior on opacity {
            NumberAnimation {
                duration: 220
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutBack
                easing.overshoot: 0.6
            }
        }

        Item {
            id: head

            x: 18
            y: 14
            width: parent.width - 36
            height: 48

            Rectangle {
                id: badge

                width: 40
                height: 40
                radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: Qt.alpha(Colours.palette.m3primary, 0.22)

                MaterialIcon {
                    anchors.centerIn: parent
                    text: win.icon
                    color: Colours.palette.m3primary
                }
            }
            StyledText {
                anchors.left: badge.right
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: win.heading
                font.pixelSize: 20
                font.bold: true
            }
            Row {
                id: extra

                anchors.right: closeBtn.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
            }
            AppButton {
                id: closeBtn

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                icon: "close"
                onActivated: win.closeRequested()
            }
        }
        Item {
            id: bodyItem

            x: 18
            y: head.y + head.height + 14
            width: parent.width - 36
            height: parent.height - y - 18
        }
    }
}

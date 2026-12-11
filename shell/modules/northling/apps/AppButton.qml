// Круглая кнопка-иконка для приложений north.OS: «пружинит» при нажатии.
import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Rectangle {
    id: btn

    property string icon
    property string label: ""
    property bool active: false
    property bool danger: false

    signal activated

    implicitWidth: label === "" ? 40 : row.implicitWidth + 28
    implicitHeight: 40
    radius: mouse.pressed ? 12 : 20
    opacity: enabled ? 1 : 0.35
    scale: mouse.pressed ? 0.93 : 1
    color: active ? Qt.alpha(Colours.palette.m3primary, 0.3) : mouse.containsMouse && enabled ? Qt.alpha(danger ? Colours.palette.m3error : Colours.palette.m3onSurface, 0.16) : Qt.alpha(Colours.palette.m3onSurface, 0.07)

    Behavior on radius {
        NumberAnimation {
            duration: 130
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: 130
        }
    }
    Behavior on scale {
        SpringAnimation {
            spring: 8
            damping: 0.4
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 8

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.icon
            color: btn.danger && mouse.containsMouse ? Colours.palette.m3error : btn.active ? Colours.palette.m3primary : Colours.palette.m3onSurface
        }
        StyledText {
            visible: btn.label !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: btn.label
            color: btn.active ? Colours.palette.m3primary : Colours.palette.m3onSurface
        }
    }
    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        enabled: btn.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.activated()
    }
}

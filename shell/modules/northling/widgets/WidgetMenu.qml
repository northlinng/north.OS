pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.northling

Rectangle {
    id: root

    property bool open: false

    width: 240
    height: column.height + 16
    radius: 22
    color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.95)
    border.width: 1
    border.color: Qt.alpha(Colours.palette.m3onSurface, 0.14)
    visible: opacity > 0
    opacity: open ? 1 : 0
    scale: open ? 1 : 0.85
    transformOrigin: Item.TopLeft

    Behavior on opacity {
        Anim {}
    }
    Behavior on scale {
        SpringAnimation {
            spring: 5
            damping: 0.3
        }
    }

    component Entry: Rectangle {
        id: entry

        property alias icon: symbol.text
        property alias text: label.text
        property bool checked: false
        property bool checkable: false

        signal picked

        width: 224
        height: 34
        radius: 17
        color: area.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.08) : "transparent"

        MaterialIcon {
            id: symbol

            x: 10
            anchors.verticalCenter: parent.verticalCenter
            color: Colours.palette.m3primary
        }
        Label {
            id: label

            x: 40
            anchors.verticalCenter: parent.verticalCenter
        }
        MaterialIcon {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            visible: entry.checkable
            text: entry.checked ? "toggle_on" : "toggle_off"
            fill: 1
            color: entry.checked ? Colours.palette.m3primary : Colours.palette.m3outline
            fontStyle: Tokens.font.icon.large
        }
        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: entry.picked()
        }
    }

    Column {
        id: column

        x: 8
        y: 8

        Repeater {
            model: Store.catalog

            Entry {
                required property var modelData

                icon: modelData.icon
                text: modelData.title
                checkable: true
                checked: Store.enabled(modelData.id)
                onPicked: Store.setEnabled(modelData.id, !checked)
            }
        }
        Rectangle {
            width: 224
            height: 1
            color: Qt.alpha(Colours.palette.m3onSurface, 0.12)
        }
        Entry {
            icon: "wallpaper"
            text: "Другая обоина"
            onPicked: Quickshell.execDetached(["caelestia", "shell", "wallpapers", "toggle"])
        }
        Entry {
            icon: "palette"
            text: "Следующий скин"
            onPicked: Quickshell.execDetached([`${NorthConfig.bin}/northling-skin`, "next"])
        }
        Entry {
            icon: "settings"
            text: "Настройки"
            onPicked: Quickshell.execDetached(["caelestia", "shell", "nexus", "open"])
        }
        Entry {
            icon: Store.layout === "free" ? "grid_view" : "open_with"
            text: Store.layout === "free" ? "Расставить сеткой" : "Расставлять самому"
            onPicked: {
                Store.setLayout(Store.layout === "free" ? "grid" : "free");
                root.open = false;
            }
        }
    }
}

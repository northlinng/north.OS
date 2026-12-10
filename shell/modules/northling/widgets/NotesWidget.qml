pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Column {
    id: root

    readonly property real wide: parent?.width ?? 0
    property real room: -1 // высота, выданная карточкой; -1 — по содержимому

    spacing: 6

    ListView {
        id: list

        width: root.wide
        height: root.room > 0 ? Math.max(40, root.room - 54) : Math.min(contentHeight, 86)
        clip: true
        spacing: 4
        model: Store.notes

        Column {
            anchors.centerIn: parent
            visible: Store.notes.length === 0
            spacing: 4

            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: list.height > 90
                text: "edit_note"
                color: Qt.alpha(Colours.palette.m3onSurface, 0.62)
                fontStyle: Tokens.font.icon.builders.large.scale(1.6).build()
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "пока пусто, напиши ниже"
                size: 13
                color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
            }
        }

        delegate: Item {
            id: note

            required property var modelData
            required property int index

            width: root.wide
            height: Math.max(26, text.implicitHeight)

            MaterialIcon {
                id: check

                anchors.verticalCenter: parent.verticalCenter
                text: note.modelData.done ? "check_circle" : "radio_button_unchecked"
                color: Colours.palette.m3primary
                fill: note.modelData.done ? 1 : 0
            }
            Label {
                id: text

                anchors.left: check.right
                anchors.leftMargin: 8
                anchors.right: due.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                text: note.modelData.text
                wrapMode: Text.Wrap
                font.strikeout: note.modelData.done
                opacity: note.modelData.done ? 0.5 : 1
            }
            Label {
                id: due

                anchors.right: remove.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                text: note.modelData.due > 0 ? Qt.formatDateTime(new Date(note.modelData.due), "HH:mm") : ""
                size: 12
                color: note.modelData.fired ? Colours.palette.m3error : Colours.palette.m3tertiary
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Store.toggleNote(note.index)
            }
            MaterialIcon {
                id: remove

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "delete"
                color: Qt.alpha(Colours.palette.m3onSurface, 0.84)

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Store.removeNote(note.index)
                }
            }
        }
    }

    Rectangle {
        width: root.wide
        height: 36
        radius: 18
        color: Qt.alpha(Colours.palette.m3onSurface, 0.08)

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            onPressed: input.forceActiveFocus()
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            border.width: input.activeFocus ? 2 : 0
            border.color: Colours.palette.m3primary
        }

        TextInput {
            id: input

            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            verticalAlignment: TextInput.AlignVCenter
            color: Colours.palette.m3onSurface
            selectionColor: Colours.palette.m3primary
            font.pixelSize: 14
            clip: true
            focus: true
            inputMethodHints: Qt.ImhNoPredictiveText
            Keys.onReturnPressed: add()
            Keys.onEnterPressed: add()
            function add(): void {
                if (text.trim() === "")
                    return;
                Store.addNote(text);
                clear();
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                visible: !input.text
                text: "15м чай · 18:30 созвон"
                color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
            }
        }
    }
}

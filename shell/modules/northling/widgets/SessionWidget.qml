pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services

Column {
    id: root

    readonly property real wide: parent?.width ?? 0

    spacing: 8

    Label {
        text: Usage.span(Usage.elapsed)
        size: 36
        bold: true
    }
    Label {
        text: Usage.top.length ? "за компом. Больше всего вот тут:" : "за компом. Открой что-нибудь, начну считать"
        size: 12
        color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
    }

    Repeater {
        model: Usage.top

        Item {
            id: row

            required property var modelData
            required property int index
            readonly property DesktopEntry entry: DesktopEntries.heuristicLookup(modelData.id)

            width: root.wide
            height: 34

            IconImage {
                id: icon

                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 30
                source: Quickshell.iconPath(row.entry?.icon ?? row.modelData.id, "application-x-executable")
            }
            Label {
                anchors.left: icon.right
                anchors.leftMargin: 10
                anchors.right: time.left
                anchors.rightMargin: 8
                text: row.entry?.name ?? row.modelData.id
                bold: true
            }
            Label {
                id: time

                anchors.right: parent.right
                text: Usage.span(row.modelData.seconds)
                size: 12
                color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
            }
            Bar {
                anchors.left: icon.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                value: row.modelData.seconds / Math.max(1, Usage.top[0]?.seconds ?? 1)
                tint: [Colours.palette.m3primary, Colours.palette.m3secondary, Colours.palette.m3tertiary][row.index % 3]
            }
        }
    }
}

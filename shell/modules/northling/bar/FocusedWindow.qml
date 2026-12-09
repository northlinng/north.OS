// Слева: какое окно сейчас в фокусе.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property ShellScreen screen

    readonly property Toplevel window: ToplevelManager.activeToplevel?.activated ? ToplevelManager.activeToplevel : null
    readonly property DesktopEntry entry: window ? DesktopEntries.heuristicLookup(window.appId) : null

    implicitHeight: 40
    clip: true

    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width

        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.window ? root.entry?.name ?? root.window.appId : "Рабочий стол"
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.small
        }
        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.window?.title || `Стол ${Hypr.monitorFor(root.screen)?.activeWorkspace?.id ?? 1}`
            font: Tokens.font.label.builders.large.weight(Font.Bold).build()
        }
    }
}

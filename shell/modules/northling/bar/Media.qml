// Что играет: клик — большой плеер, правая — пауза, колесо — треки, правая кнопка — следующий.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    readonly property MprisPlayer player: Players.active

    implicitWidth: 170
    implicitHeight: parent?.height ?? 40

    Timer {
        running: root.player?.playbackState === MprisPlaybackState.Playing
        interval: 1000
        repeat: true
        onTriggered: root.player?.positionChanged()
    }

    Ring {
        id: ring

        anchors.verticalCenter: parent.verticalCenter
        value: root.player && root.player.length > 0 ? root.player.position / root.player.length : 0
        icon: root.player?.isPlaying ? "pause" : "music_note"
        tint: Colours.palette.m3tertiary
    }
    StyledText {
        anchors.left: ring.right
        anchors.leftMargin: 7
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        text: root.player?.trackTitle || "тишина"
        color: root.player ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
        font: Tokens.font.label.large
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => {
            if (e.button === Qt.RightButton)
                root.player?.togglePlaying();
            else
                Quickshell.execDetached(["caelestia", "shell", "player", "toggle"]);
        }
        onWheel: e => {
            if (e.angleDelta.y > 0)
                root.player?.previous();
            else
                root.player?.next();
        }
    }
}

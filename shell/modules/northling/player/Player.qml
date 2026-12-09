// Большой плеер: обложка, перемотка, громкость, смена плеера. Super+B или клик по музыке в панели.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Caelestia.Config
import qs.components
import qs.modules.northling
import qs.services

Scope {
    id: root

    property bool shown: false
    readonly property MprisPlayer p: Players.active

    function time(sec: real): string {
        if (!(sec >= 0))
            return "0:00";
        const s = Math.floor(sec);
        const m = Math.floor(s / 60);
        const h = Math.floor(m / 60);
        const pad = n => (n < 10 ? "0" : "") + n;
        return h > 0 ? `${h}:${pad(m % 60)}:${pad(s % 60)}` : `${m}:${pad(s % 60)}`;
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        target: "player"
    }

    Timer {
        running: root.shown && root.p?.isPlaying
        interval: 500
        repeat: true
        onTriggered: root.p?.positionChanged()
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData

            screen: modelData
            visible: root.shown && modelData === Quickshell.screens[0]
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.namespace: "northling-player"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Colours.palette.m3scrim, 0.62)
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.shown = false
            }

            Rectangle {
                id: card

                readonly property string art: Players.getArtUrl(root.p)

                anchors.centerIn: parent
                width: Math.min(win.width - 80, 900)
                height: 400
                radius: 34
                color: Qt.alpha(Colours.palette.m3surface, 0.92)
                border.width: 1
                border.color: Qt.alpha(Colours.palette.m3onSurface, 0.12)
                scale: win.visible ? 1 : 0.94
                opacity: win.visible ? 1 : 0
                focus: win.visible
                Keys.onEscapePressed: root.shown = false
                Keys.onSpacePressed: root.p?.togglePlaying()
                Keys.onLeftPressed: root.p?.previous()
                Keys.onRightPressed: root.p?.next()

                Behavior on scale {
                    NumberAnimation {
                        duration: 240
                        easing.type: Easing.OutBack
                        easing.overshoot: 0.5
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 160
                    }
                }

                // появление по частям: обложка, текст, ползунок, кнопки
                Stagger {
                    id: sCover

                    when: win.visible
                    index: 0
                    overshoot: 1.5
                }
                Stagger {
                    id: sInfo

                    when: win.visible
                    index: 1
                    step: 70
                }
                Stagger {
                    id: sSeek

                    when: win.visible
                    index: 2
                    step: 70
                }
                Stagger {
                    id: sBtns

                    when: win.visible
                    index: 3
                    step: 70
                    overshoot: 2
                }

                // размытая обложка как фон
                Image {
                    id: backdrop

                    anchors.fill: parent
                    source: card.art
                    fillMode: Image.PreserveAspectCrop
                    visible: false
                    asynchronous: true
                    layer.enabled: true
                }
                Rectangle {
                    id: round

                    anchors.fill: parent
                    radius: card.radius
                    visible: false
                    layer.enabled: true
                }
                MultiEffect {
                    anchors.fill: parent
                    source: backdrop
                    visible: card.art !== ""
                    blurEnabled: true
                    blur: 1
                    blurMax: 64
                    opacity: 0.35
                    maskEnabled: true
                    maskSource: round
                }

                MouseArea {
                    anchors.fill: parent
                }

                // обложка
                Rectangle {
                    id: cover

                    x: 36
                    anchors.verticalCenter: parent.verticalCenter
                    opacity: sCover.value
                    scale: (0.8 + 0.2 * sCover.value) * (root.p?.isPlaying ? breathe : 1)
                    rotation: (1 - sCover.value) * -8
                    property real breathe: 1

                    SequentialAnimation on breathe {
                        running: root.p?.isPlaying ?? false
                        loops: Animation.Infinite

                        NumberAnimation {
                            to: 1.018
                            duration: 1400
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            to: 1
                            duration: 1400
                            easing.type: Easing.InOutSine
                        }
                    }
                    width: 328
                    height: 328
                    radius: 26
                    color: Colours.palette.m3surfaceContainerHigh

                    Image {
                        id: coverImg

                        anchors.fill: parent
                        source: card.art
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: false
                        layer.enabled: true
                    }
                    Rectangle {
                        id: coverMask

                        anchors.fill: parent
                        radius: cover.radius
                        visible: false
                        layer.enabled: true
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: coverImg
                        visible: card.art !== ""
                        maskEnabled: true
                        maskSource: coverMask
                    }
                    MaterialIcon {
                        anchors.centerIn: parent
                        visible: card.art === ""
                        text: "music_note"
                        color: Colours.palette.m3outline
                        fontStyle: Tokens.font.icon.builders.large.scale(4).build()
                    }
                }

                Column {
                    id: info

                    x: cover.x + cover.width + 36
                    y: 36
                    width: parent.width - x - 36
                    spacing: 6
                    opacity: sInfo.value
                    transform: Translate {
                        x: (1 - sInfo.value) * 30
                    }

                    StyledText {
                        width: parent.width
                        elide: Text.ElideRight
                        text: root.p ? (root.p.trackTitle || "Без названия") : "Тишина"
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.title.builders.large.weight(Font.Black).build()
                    }
                    StyledText {
                        width: parent.width
                        elide: Text.ElideRight
                        text: root.p ? (root.p.trackArtist || "Неизвестный исполнитель") : "Включи что-нибудь в плеере :3"
                        color: Colours.palette.m3primary
                        font: Tokens.font.title.builders.small.weight(Font.Bold).build()
                    }
                    StyledText {
                        width: parent.width
                        elide: Text.ElideRight
                        visible: text !== ""
                        text: root.p?.trackAlbum ?? ""
                        color: Colours.palette.m3onSurfaceVariant
                    }
                    // эквалайзер: пляшет, пока играет музыка
                    Row {
                        spacing: 4
                        height: 22

                        Repeater {
                            model: 5

                            Rectangle {
                                id: bar

                                required property int index

                                width: 5
                                radius: 2.5
                                anchors.bottom: parent.bottom
                                color: Colours.palette.m3primary
                                height: 5

                                SequentialAnimation on height {
                                    running: root.p?.isPlaying ?? false
                                    loops: Animation.Infinite
                                    onRunningChanged: if (!running)
                                        bar.height = 5

                                    NumberAnimation {
                                        to: 8 + ((bar.index * 7) % 14)
                                        duration: 260 + bar.index * 70
                                        easing.type: Easing.InOutSine
                                    }
                                    NumberAnimation {
                                        to: 22 - ((bar.index * 5) % 12)
                                        duration: 330 + bar.index * 55
                                        easing.type: Easing.InOutSine
                                    }
                                    NumberAnimation {
                                        to: 5
                                        duration: 240 + bar.index * 40
                                        easing.type: Easing.InOutSine
                                    }
                                }
                            }
                        }
                    }
                }

                // перемотка
                Item {
                    id: seek

                    readonly property real frac: root.p && root.p.length > 0 ? Math.max(0, Math.min(1, root.p.position / root.p.length)) : 0

                    x: info.x
                    y: 190
                    width: info.width
                    height: 34
                    opacity: sSeek.value
                    transform: Translate {
                        x: (1 - sSeek.value) * 30
                    }
                    enabled: root.p?.canSeek ?? false

                    Rectangle {
                        id: seekTrack

                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 8
                        radius: 4
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.14)

                        Rectangle {
                            width: Math.max(8, parent.width * seek.frac)
                            height: parent.height
                            radius: 4
                            color: Colours.palette.m3primary
                        }
                    }
                    Rectangle {
                        x: seekTrack.width * seek.frac - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        radius: 9
                        color: Colours.palette.m3primary
                        scale: seekArea.pressed ? 1.3 : 1

                        Behavior on scale {
                            NumberAnimation {
                                duration: 100
                            }
                        }
                    }
                    MouseArea {
                        id: seekArea

                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        function jump(x: real): void {
                            if (root.p && root.p.length > 0)
                                root.p.position = Math.max(0, Math.min(1, x / width)) * root.p.length;
                        }
                        onPressed: e => jump(e.x)
                        onPositionChanged: e => {
                            if (pressed)
                                jump(e.x);
                        }
                    }
                    StyledText {
                        anchors.left: parent.left
                        anchors.top: parent.bottom
                        text: root.time(root.p?.position ?? 0)
                        color: Colours.palette.m3onSurfaceVariant
                        font.pixelSize: 13
                    }
                    StyledText {
                        anchors.right: parent.right
                        anchors.top: parent.bottom
                        text: root.time(root.p?.length ?? 0)
                        color: Colours.palette.m3onSurfaceVariant
                        font.pixelSize: 13
                    }
                }

                // кнопки
                Row {
                    x: info.x
                    y: 252
                    spacing: 14
                    opacity: sBtns.value
                    transform: Translate {
                        y: (1 - sBtns.value) * 26
                    }

                    component Btn: Rectangle {
                        id: b

                        property string icon
                        property bool big: false
                        property bool lit: false
                        property bool allowed: true
                        signal clicked

                        width: big ? 68 : 50
                        height: width
                        radius: width / 2
                        opacity: allowed ? 1 : 0.35
                        color: big ? Colours.palette.m3primary : lit ? Qt.alpha(Colours.palette.m3primary, 0.3) : Qt.alpha(Colours.palette.m3onSurface, 0.1)
                        scale: ma.pressed ? 0.9 : ma.containsMouse ? 1.08 : 1

                        Behavior on scale {
                            SpringAnimation {
                                spring: 5
                                damping: 0.35
                            }
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: b.icon
                            fill: 1
                            color: b.big ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                            fontStyle: Tokens.font.icon.builders.large.scale(b.big ? 1.5 : 1.1).build()
                        }
                        MouseArea {
                            id: ma

                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: b.allowed
                            cursorShape: Qt.PointingHandCursor
                            onClicked: b.clicked()
                        }
                    }

                    Btn {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "shuffle"
                        lit: root.p?.shuffle ?? false
                        allowed: root.p?.shuffleSupported ?? false
                        onClicked: root.p.shuffle = !root.p.shuffle
                    }
                    Btn {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "skip_previous"
                        allowed: root.p?.canGoPrevious ?? false
                        onClicked: root.p.previous()
                    }
                    Btn {
                        anchors.verticalCenter: parent.verticalCenter
                        big: true
                        icon: root.p?.isPlaying ? "pause" : "play_arrow"
                        allowed: root.p !== null
                        onClicked: root.p.togglePlaying()
                    }
                    Btn {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "skip_next"
                        allowed: root.p?.canGoNext ?? false
                        onClicked: root.p.next()
                    }
                    Btn {
                        anchors.verticalCenter: parent.verticalCenter
                        icon: root.p?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                        lit: (root.p?.loopState ?? MprisLoopState.None) !== MprisLoopState.None
                        allowed: root.p?.loopSupported ?? false
                        onClicked: root.p.loopState = root.p.loopState === MprisLoopState.None ? MprisLoopState.Playlist : root.p.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
                    }
                }

                // громкость
                Item {
                    x: info.x
                    y: 336
                    width: info.width
                    height: 30
                    visible: root.p?.volumeSupported ?? false

                    MaterialIcon {
                        id: vol

                        anchors.verticalCenter: parent.verticalCenter
                        text: (root.p?.volume ?? 0) <= 0.01 ? "volume_off" : (root.p?.volume ?? 0) < 0.5 ? "volume_down" : "volume_up"
                        color: Colours.palette.m3onSurfaceVariant
                    }
                    Rectangle {
                        id: volTrack

                        anchors.left: vol.right
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        height: 6
                        radius: 3
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.14)

                        Rectangle {
                            width: Math.max(6, parent.width * (root.p?.volume ?? 0))
                            height: parent.height
                            radius: 3
                            color: Colours.palette.m3tertiary
                        }
                        MouseArea {
                            anchors.fill: parent
                            anchors.topMargin: -10
                            anchors.bottomMargin: -10
                            cursorShape: Qt.PointingHandCursor
                            function set(x: real): void {
                                if (root.p)
                                    root.p.volume = Math.max(0, Math.min(1, x / width));
                            }
                            onPressed: e => set(e.x)
                            onPositionChanged: e => {
                                if (pressed)
                                    set(e.x);
                            }
                        }
                    }
                }

                // другие плееры
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 28
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    spacing: 6
                    visible: Players.list.length > 1

                    Repeater {
                        model: Players.list

                        Rectangle {
                            id: tab

                            required property var modelData

                            width: tabText.implicitWidth + 22
                            height: 28
                            radius: 14
                            color: Players.active === modelData ? Colours.palette.m3secondaryContainer : Qt.alpha(Colours.palette.m3onSurface, 0.08)

                            StyledText {
                                id: tabText

                                anchors.centerIn: parent
                                text: Players.getIdentity(tab.modelData)
                                font.pixelSize: 12
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Players.manualActive = tab.modelData
                            }
                        }
                    }
                }
            }
        }
    }
}

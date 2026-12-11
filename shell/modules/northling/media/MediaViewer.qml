// Универсальный медиаплеер north.OS: музыка (mp3/flac/ogg…), картинки, видео.
// Музыка играет через mpv (IPC-сокет) с обложкой, лирикс и плейлистом папки; картинки: просмотр с зумом;
// видео открывается в окне mpv. IPC: `caelestia shell media open <путь>`, `caelestia shell media toggle`.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.components.controls
import qs.modules.northling
import qs.services
import qs.utils

Scope {
    id: root

    readonly property var audioExt: ["mp3", "flac", "ogg", "opus", "wav", "m4a", "aac", "wma", "oga"]
    readonly property var imageExt: ["png", "jpg", "jpeg", "webp", "gif", "bmp", "avif", "svg"]
    readonly property var videoExt: ["mp4", "mkv", "webm", "avi", "mov", "m4v", "flv", "ts"]
    readonly property string sockPath: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/northling-mpv.sock"

    property bool shown: false
    property string mode: "audio"          // audio | image
    property var files: []                  // плейлист папки (пути)
    property int index: 0
    property bool showList: false

    // состояние mpv
    property real pos: 0
    property real dur: 0
    property bool paused: true
    property real vol: 80
    property bool loopAll: false
    property var meta: ({})
    property string curPath: ""
    property string cover: ""
    property int coverSeq: 0

    // картинки
    property real zoom: 1

    readonly property string title: meta.title || baseName(curPath)
    readonly property string artist: meta.artist || ""
    readonly property string album: meta.album || ""

    function ext(p: string): string {
        const i = p.lastIndexOf(".");
        return i < 0 ? "" : p.slice(i + 1).toLowerCase();
    }

    function baseName(p: string): string {
        const n = p.split("/").pop();
        const i = n.lastIndexOf(".");
        return i > 0 ? n.slice(0, i) : n;
    }

    function time(sec: real): string {
        if (!(sec >= 0))
            return "0:00";
        const s = Math.floor(sec), m = Math.floor(s / 60), h = Math.floor(m / 60);
        const pad = n => (n < 10 ? "0" : "") + n;
        return h > 0 ? `${h}:${pad(m % 60)}:${pad(s % 60)}` : `${m}:${pad(s % 60)}`;
    }

    property string pendingPath: ""

    function open(path: string): void {
        path = path.replace(/^~/, Paths.home);
        const e = ext(path);
        if (videoExt.includes(e)) {
            Quickshell.execDetached(["mpv", "--force-window=yes", "--autofit=70%", "--", path]);
            return;
        }
        if (!audioExt.includes(e) && !imageExt.includes(e)) {
            Quickshell.execDetached(["xdg-open", path]);
            return;
        }
        pendingPath = path;
        mode = audioExt.includes(e) ? "audio" : "image";
        const exts = mode === "audio" ? audioExt : imageExt;
        lister.command = ["sh", "-c", 'find "$1" -maxdepth 1 -type f | sort -V', "sh", path.slice(0, path.lastIndexOf("/")) || "/"];
        lister.exts = exts;
        lister.running = true;
    }

    function startAudio(): void {
        stopAudio();
        startTimer.restart();
    }

    function stopAudio(): void {
        mpv.running = false;
        sock.connected = false;
    }

    function cmd(arr: var): void {
        if (!sock.connected)
            return;
        sock.write(JSON.stringify({ command: arr }) + "\n");
        sock.flush();
    }

    function onMpv(ev: var): void {
        if (ev.event === "property-change") {
            const v = ev.data;
            switch (ev.name) {
            case "time-pos":
                pos = v ?? 0;
                break;
            case "duration":
                dur = v ?? 0;
                break;
            case "pause":
                paused = !!v;
                break;
            case "volume":
                vol = v ?? vol;
                break;
            case "playlist-pos":
                if (v !== null && v >= 0)
                    index = v;
                break;
            case "metadata": {
                const m = {};
                for (const k in (v || {}))
                    m[k.toLowerCase()] = v[k];
                meta = m;
                break;
            }
            case "path":
                if (v) {
                    curPath = v;
                    loadCover(v);
                }
                break;
            }
        }
    }

    function loadCover(p: string): void {
        coverSeq++;
        const out = `${Paths.cache}/northling-cover-${coverSeq % 4}.jpg`;
        coverProc.out = out;
        coverProc.command = ["sh", "-c", 'mkdir -p "$(dirname "$2")"; rm -f "$2"; d=$(dirname "$1"); ' + 'ffmpeg -v quiet -y -i "$1" -an -frames:v 1 -c:v mjpeg "$2" 2>/dev/null; ' + 'if [ ! -s "$2" ]; then for n in cover folder front album Cover Folder; do for x in jpg jpeg png; do [ -f "$d/$n.$x" ] && cp "$d/$n.$x" "$2" && break 2; done; done; fi; ' + '[ -s "$2" ] && echo "$2"', "sh", p, out];
        cover = "";
        coverProc.running = false;
        coverProc.running = true;
    }

    function seek(sec: real): void {
        cmd(["seek", sec, "absolute"]);
    }

    function step(d: int): void {
        if (mode === "image") {
            index = (index + d + files.length) % files.length;
            zoom = 1;
        } else {
            cmd([d > 0 ? "playlist-next" : "playlist-prev"]);
        }
    }

    Process {
        id: lister

        property var exts: []

        stdout: StdioCollector {
            onStreamFinished: {
                const all = text.split("\n").filter(l => l !== "" && lister.exts.includes(root.ext(l)));
                root.files = all.length > 0 ? all : [root.pendingPath];
                const i = root.files.indexOf(root.pendingPath);
                root.index = i < 0 ? 0 : i;
                root.zoom = 1;
                root.meta = ({});
                root.pos = 0;
                root.dur = 0;
                root.shown = true;
                if (root.mode === "audio")
                    root.startAudio();
                else
                    root.stopAudio();
            }
        }
    }

    Timer {
        id: startTimer

        interval: 200
        onTriggered: {
            mpv.command = ["mpv", "--no-video", "--no-terminal", "--keep-open=yes", `--input-ipc-server=${root.sockPath}`, `--playlist-start=${root.index}`, `--volume=${root.vol}`, "--", ...root.files];
            mpv.running = true;
            connectTimer.tries = 0;
            connectTimer.start();
        }
    }

    Process {
        id: mpv
    }

    Timer {
        id: connectTimer

        property int tries: 0

        interval: 150
        repeat: true
        onTriggered: {
            if (sock.connected || !mpv.running || ++tries > 40) {
                stop();
                return;
            }
            sock.connected = true;
        }
    }

    Socket {
        id: sock

        path: root.sockPath
        parser: SplitParser {
            onRead: line => {
                try {
                    root.onMpv(JSON.parse(line));
                } catch (e) {}
            }
        }
        onConnectedChanged: {
            if (!connected)
                return;
            let id = 1;
            for (const p of ["time-pos", "duration", "pause", "volume", "playlist-pos", "metadata", "path"])
                root.cmd(["observe_property", id++, p]);
        }
    }

    Process {
        id: coverProc

        property string out

        stdout: StdioCollector {
            onStreamFinished: root.cover = text.trim() !== "" ? `file://${text.trim()}` : ""
        }
    }

    onCurPathChanged: {
        if (mode === "audio" && curPath !== "")
            Lyrics.setTrack(artist, title, album, dur);
    }
    onMetaChanged: {
        if (mode === "audio" && curPath !== "")
            Lyrics.setTrack(artist, title, album, dur);
    }
    onShownChanged: {
        if (!shown)
            stopAudio();
    }

    IpcHandler {
        function open(path: string): void {
            root.open(path);
        }

        function toggle(): void {
            if (root.shown)
                root.shown = false;
        }

        target: "media"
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
            WlrLayershell.namespace: "northling-media"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Colours.palette.m3scrim, 0.55)
                opacity: win.visible ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 220
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.shown = false
            }

            Rectangle {
                id: card

                anchors.centerIn: parent
                width: root.mode === "audio" ? Math.min(980, parent.width - 80) : Math.min(1240, parent.width - 80)
                height: root.mode === "audio" ? Math.min(600, parent.height - 80) : Math.min(780, parent.height - 80)
                radius: 36
                color: Qt.alpha(Colours.palette.m3surface, 0.96)
                border.width: 1
                border.color: Qt.alpha(Colours.palette.m3onSurface, 0.12)
                scale: win.visible ? 1 : 0.9
                opacity: win.visible ? 1 : 0
                focus: win.visible
                clip: true

                Behavior on width {
                    NumberAnimation {
                        duration: 320
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: 320
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: 320
                        easing.type: Easing.OutBack
                        easing.overshoot: 0.7
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                    }
                }

                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape)
                        root.shown = false;
                    else if (e.key === Qt.Key_Space && root.mode === "audio")
                        root.cmd(["cycle", "pause"]);
                    else if (e.key === Qt.Key_Right)
                        root.mode === "audio" ? root.seek(root.pos + 10) : root.step(1);
                    else if (e.key === Qt.Key_Left)
                        root.mode === "audio" ? root.seek(Math.max(0, root.pos - 10)) : root.step(-1);
                    else if (e.key === Qt.Key_N || e.key === Qt.Key_Down)
                        root.step(1);
                    else if (e.key === Qt.Key_P || e.key === Qt.Key_Up)
                        root.step(-1);
                    else if (e.key === Qt.Key_L && root.mode === "audio")
                        root.showList = !root.showList;
                    else if (e.key === Qt.Key_Plus || e.key === Qt.Key_Equal)
                        root.zoom = Math.min(8, root.zoom * 1.25);
                    else if (e.key === Qt.Key_Minus)
                        root.zoom = Math.max(0.2, root.zoom / 1.25);
                    else if (e.key === Qt.Key_0)
                        root.zoom = 1;
                    else
                        return;
                    e.accepted = true;
                }

                MouseArea {
                    anchors.fill: parent
                }

                // ═════ музыка ═════
                Item {
                    anchors.fill: parent
                    visible: root.mode === "audio"

                    // обложка
                    Item {
                        id: coverBox

                        x: 36
                        y: 36
                        width: Math.min(parent.height - 72, 380)
                        height: width

                        Rectangle {
                            id: coverBg

                            anchors.fill: parent
                            radius: root.paused ? 44 : 190
                            color: Qt.alpha(Colours.palette.m3primary, 0.18)
                            scale: root.paused ? 0.94 : 1

                            Behavior on radius {
                                NumberAnimation {
                                    duration: 700
                                    easing.type: Easing.InOutCubic
                                }
                            }
                            Behavior on scale {
                                SpringAnimation {
                                    spring: 3
                                    damping: 0.35
                                }
                            }

                            MaterialIcon {
                                anchors.centerIn: parent
                                visible: root.cover === ""
                                text: "music_note"
                                color: Colours.palette.m3primary
                                fontStyle: Tokens.font.icon.builders.extraLarge.scale(3).build()
                            }
                            Image {
                                id: coverImg

                                anchors.fill: parent
                                source: root.cover
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: false
                                sourceSize.width: 760
                                sourceSize.height: 760
                            }
                            Rectangle {
                                id: maskRect

                                anchors.fill: parent
                                radius: coverBg.radius
                                visible: false
                                layer.enabled: true
                            }
                            MultiEffect {
                                anchors.fill: parent
                                source: coverImg
                                visible: coverImg.status === Image.Ready
                                maskEnabled: true
                                maskSource: maskRect
                            }
                        }
                    }

                    // правая часть
                    Item {
                        id: right

                        x: coverBox.x + coverBox.width + 36
                        y: 36
                        width: parent.width - x - 36
                        height: parent.height - 72

                        StyledText {
                            id: tTitle

                            width: parent.width
                            elide: Text.ElideRight
                            text: root.title
                            font.pixelSize: 30
                            font.bold: true
                        }
                        StyledText {
                            id: tArtist

                            y: tTitle.height + 2
                            width: parent.width
                            elide: Text.ElideRight
                            text: [root.artist, root.album].filter(s => s !== "").join("  ·  ") || `${root.index + 1} из ${root.files.length}`
                            color: Colours.palette.m3primary
                            font.pixelSize: 16
                        }

                        // лирикс / плейлист
                        Item {
                            id: body

                            y: 84
                            width: parent.width
                            height: parent.height - 84 - 150
                            clip: true

                            ListView {
                                id: lyr

                                anchors.fill: parent
                                visible: !root.showList
                                model: Lyrics.lyrics
                                interactive: true
                                spacing: 6
                                clip: true
                                currentIndex: Lyrics.hasLyrics ? Lyrics.indexForTime(root.pos) : -1
                                highlightRangeMode: ListView.ApplyRange
                                preferredHighlightBegin: height / 2 - 24
                                preferredHighlightEnd: height / 2 + 24
                                highlightMoveDuration: 380

                                delegate: StyledText {
                                    id: ln

                                    required property string modelData
                                    required property int index
                                    readonly property bool now: index === lyr.currentIndex

                                    width: lyr.width
                                    text: modelData === "" ? "♪" : modelData
                                    wrapMode: Text.WordWrap
                                    color: now ? Colours.palette.m3primary : Colours.palette.m3onSurface
                                    opacity: now ? 1 : Math.max(0.22, 0.65 - Math.abs(index - lyr.currentIndex) * 0.14)
                                    font.pixelSize: now ? 24 : 18
                                    font.bold: now

                                    Behavior on font.pixelSize {
                                        NumberAnimation {
                                            duration: 200
                                        }
                                    }
                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: 250
                                        }
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.seek(Lyrics.timeForIndex(ln.index))
                                    }
                                }
                            }
                            Column {
                                anchors.centerIn: parent
                                visible: !root.showList && !Lyrics.hasLyrics
                                spacing: 8

                                MaterialIcon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Lyrics.loading ? "hourglass_top" : "lyrics"
                                    color: Qt.alpha(Colours.palette.m3onSurface, 0.35)
                                    fontStyle: Tokens.font.icon.builders.extraLarge.scale(1.6).build()
                                }
                                StyledText {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Lyrics.loading ? "Ищу текст…" : "Текста нет"
                                    color: Qt.alpha(Colours.palette.m3onSurface, 0.5)
                                }
                            }

                            ListView {
                                anchors.fill: parent
                                visible: root.showList
                                model: root.files
                                clip: true
                                spacing: 3
                                currentIndex: root.index
                                onVisibleChanged: if (visible)
                                    positionViewAtIndex(root.index, ListView.Center)

                                delegate: Rectangle {
                                    id: row

                                    required property string modelData
                                    required property int index

                                    width: ListView.view.width
                                    height: 38
                                    radius: row.index === root.index || rm.containsMouse ? 12 : 19
                                    color: row.index === root.index ? Qt.alpha(Colours.palette.m3primary, 0.22) : rm.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.08) : "transparent"

                                    Behavior on radius {
                                        NumberAnimation {
                                            duration: 180
                                        }
                                    }

                                    StyledText {
                                        x: 16
                                        width: parent.width - 32
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideRight
                                        text: `${row.index + 1}. ${root.baseName(row.modelData)}`
                                        color: row.index === root.index ? Colours.palette.m3primary : Colours.palette.m3onSurface
                                    }
                                    MouseArea {
                                        id: rm

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.cmd(["playlist-play-index", row.index])
                                    }
                                }
                            }
                        }

                        // перемотка
                        Item {
                            id: seekBar

                            y: parent.height - 140
                            width: parent.width
                            height: 30

                            StyledText {
                                text: root.time(root.pos)
                                color: Qt.alpha(Colours.palette.m3onSurface, 0.6)
                                font.pixelSize: 13
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            StyledText {
                                anchors.right: parent.right
                                text: root.time(root.dur)
                                color: Qt.alpha(Colours.palette.m3onSurface, 0.6)
                                font.pixelSize: 13
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Rectangle {
                                id: track

                                x: 52
                                width: parent.width - 104
                                height: sk.pressed || sk.containsMouse ? 12 : 8
                                radius: height / 2
                                anchors.verticalCenter: parent.verticalCenter
                                color: Qt.alpha(Colours.palette.m3onSurface, 0.14)

                                Behavior on height {
                                    NumberAnimation {
                                        duration: 140
                                    }
                                }

                                Rectangle {
                                    width: root.dur > 0 ? parent.width * Math.min(1, root.pos / root.dur) : 0
                                    height: parent.height
                                    radius: parent.radius
                                    color: Colours.palette.m3primary
                                }
                                MouseArea {
                                    id: sk

                                    anchors.fill: parent
                                    anchors.topMargin: -10
                                    anchors.bottomMargin: -10
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: e => root.seek(root.dur * Math.max(0, Math.min(1, e.x / width)))
                                    onPositionChanged: e => {
                                        if (pressed)
                                            root.seek(root.dur * Math.max(0, Math.min(1, e.x / width)));
                                    }
                                }
                            }
                        }

                        // кнопки
                        Row {
                            y: parent.height - 92
                            spacing: 10

                            MBtn {
                                icon: "skip_previous"
                                onActivated: root.step(-1)
                            }
                            MBtn {
                                icon: root.paused ? "play_arrow" : "pause"
                                big: true
                                onActivated: root.cmd(["cycle", "pause"])
                            }
                            MBtn {
                                icon: "skip_next"
                                onActivated: root.step(1)
                            }
                            MBtn {
                                icon: root.loopAll ? "repeat_on" : "repeat"
                                active: root.loopAll
                                onActivated: {
                                    root.loopAll = !root.loopAll;
                                    root.cmd(["set_property", "loop-playlist", root.loopAll ? "inf" : "no"]);
                                }
                            }
                            MBtn {
                                icon: root.showList ? "lyrics" : "queue_music"
                                active: root.showList
                                onActivated: root.showList = !root.showList
                            }
                        }

                        // громкость
                        Row {
                            anchors.right: parent.right
                            y: parent.height - 78
                            spacing: 10

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.vol < 1 ? "volume_off" : root.vol < 50 ? "volume_down" : "volume_up"
                                color: Qt.alpha(Colours.palette.m3onSurface, 0.7)
                            }
                            Rectangle {
                                width: 130
                                height: vm.pressed || vm.containsMouse ? 10 : 6
                                radius: height / 2
                                anchors.verticalCenter: parent.verticalCenter
                                color: Qt.alpha(Colours.palette.m3onSurface, 0.14)

                                Behavior on height {
                                    NumberAnimation {
                                        duration: 140
                                    }
                                }

                                Rectangle {
                                    width: parent.width * Math.min(1, root.vol / 100)
                                    height: parent.height
                                    radius: parent.radius
                                    color: Colours.palette.m3secondary
                                }
                                MouseArea {
                                    id: vm

                                    function setV(x) {
                                        root.vol = Math.round(100 * Math.max(0, Math.min(1, x / width)));
                                        root.cmd(["set_property", "volume", root.vol]);
                                    }

                                    anchors.fill: parent
                                    anchors.topMargin: -10
                                    anchors.bottomMargin: -10
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onPressed: e => setV(e.x)
                                    onPositionChanged: e => {
                                        if (pressed)
                                            setV(e.x);
                                    }
                                }
                            }
                        }
                    }
                }

                // ═════ картинки ═════
                Item {
                    anchors.fill: parent
                    visible: root.mode === "image"

                    Flickable {
                        id: fl

                        anchors.fill: parent
                        anchors.bottomMargin: 64
                        contentWidth: Math.max(width, img.width)
                        contentHeight: Math.max(height, img.height)
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Image {
                            id: img

                            readonly property real fit: status === Image.Ready ? Math.min(fl.width / implicitWidth, fl.height / implicitHeight, 1) : 1

                            source: root.mode === "image" && root.files.length > 0 ? `file://${root.files[root.index]}` : ""
                            width: implicitWidth * fit * root.zoom
                            height: implicitHeight * fit * root.zoom
                            x: Math.max(0, (fl.contentWidth - width) / 2)
                            y: Math.max(0, (fl.contentHeight - height) / 2)
                            asynchronous: true
                            smooth: true
                            opacity: status === Image.Ready ? 1 : 0

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 260
                                }
                            }
                            Behavior on width {
                                NumberAnimation {
                                    duration: 160
                                    easing.type: Easing.OutCubic
                                }
                            }
                            Behavior on height {
                                NumberAnimation {
                                    duration: 160
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.NoButton
                            onWheel: e => {
                                root.zoom = Math.max(0.2, Math.min(8, root.zoom * (e.angleDelta.y > 0 ? 1.15 : 1 / 1.15)));
                            }
                        }
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 12
                        spacing: 10

                        MBtn {
                            icon: "chevron_left"
                            onActivated: root.step(-1)
                        }
                        Rectangle {
                            width: cap.implicitWidth + 36
                            height: 44
                            radius: 22
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.07)

                            StyledText {
                                id: cap

                                anchors.centerIn: parent
                                text: `${root.index + 1} / ${root.files.length}  ·  ${(root.files[root.index] || "").split("/").pop()}  ·  ${Math.round(root.zoom * 100)}%`
                                font.pixelSize: 14
                            }
                        }
                        MBtn {
                            icon: "zoom_out"
                            onActivated: root.zoom = Math.max(0.2, root.zoom / 1.25)
                        }
                        MBtn {
                            icon: "zoom_in"
                            onActivated: root.zoom = Math.min(8, root.zoom * 1.25)
                        }
                        MBtn {
                            icon: "fit_screen"
                            onActivated: root.zoom = 1
                        }
                        MBtn {
                            icon: "chevron_right"
                            onActivated: root.step(1)
                        }
                    }
                }

                MBtn {
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 14
                    icon: "close"
                    onActivated: root.shown = false
                }
            }
        }
    }

    component MBtn: Rectangle {
        id: b

        property string icon
        property bool active: false
        property bool big: false

        signal activated

        width: big ? 64 : 48
        height: big ? 64 : 48
        radius: bm.pressed ? 14 : height / 2
        scale: bm.pressed ? 0.9 : 1
        color: big ? Colours.palette.m3primary : active ? Qt.alpha(Colours.palette.m3primary, 0.3) : bm.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.16) : Qt.alpha(Colours.palette.m3onSurface, 0.07)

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

        MaterialIcon {
            anchors.centerIn: parent
            text: b.icon
            color: b.big ? Colours.palette.m3onPrimary : b.active ? Colours.palette.m3primary : Colours.palette.m3onSurface
            fontStyle: Tokens.font.icon.builders.large.scale(b.big ? 1.5 : 1.1).build()
            fill: b.big ? 1 : 0
        }
        MouseArea {
            id: bm

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: b.activated()
        }
    }
}

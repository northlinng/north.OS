// neonexp — Neo Northling Explorer. Свой файловый менеджер в стиле системы (Super+E).
// Оверлей-окно: путь-«хлебные крошки», сайдбар мест, сетка/список, поиск, копировать/вырезать/вставить,
// переименовать, новая папка, в корзину. Мышь и клавиатура (см. подсказку внизу). IPC: `caelestia shell neonexp toggle|open <путь>`.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import Caelestia.Models
import qs.components
import qs.components.controls
import qs.components.images
import qs.modules.northling
import qs.services
import qs.utils

Scope {
    id: root

    property bool shown: false
    property string cwd: Paths.home
    property var backStack: []
    property var fwdStack: []
    property var sel: ({})          // path → true
    property var clip: ({ paths: [], cut: false })
    property string query: ""
    property bool hidden: false
    property bool listView: false
    property string dialog: ""      // "", "rename", "mkdir"
    property string toast: ""
    property bool editingPath: false

    readonly property var selPaths: Object.keys(sel)
    readonly property var places: [
        { n: "Домой", i: "home", p: Paths.home },
        { n: "Рабочий стол", i: "desktop_windows", p: Paths.home + "/Desktop" },
        { n: "Документы", i: "description", p: Paths.home + "/Documents" },
        { n: "Загрузки", i: "download", p: Paths.home + "/Downloads" },
        { n: "Картинки", i: "image", p: Paths.pictures },
        { n: "Музыка", i: "music_note", p: Paths.home + "/Music" },
        { n: "Видео", i: "movie", p: Paths.videos },
        { n: "Корзина", i: "delete", p: Paths.home + "/.local/share/Trash/files" },
        { n: "Корень", i: "storage", p: "/" }
    ]
    readonly property var crumbs: {
        const out = [];
        let acc = "";
        const home = Paths.home;
        let rest = cwd;
        if (cwd === home || cwd.startsWith(home + "/")) {
            out.push({ label: "~", path: home });
            acc = home;
            rest = cwd.slice(home.length);
        } else {
            out.push({ label: "/", path: "/" });
        }
        for (const part of rest.split("/").filter(s => s !== "")) {
            acc += "/" + part;
            out.push({ label: part, path: acc });
        }
        return out;
    }
    readonly property bool inTrash: cwd.indexOf("/.local/share/Trash") >= 0

    function say(t: string): void {
        toast = t;
        toastTimer.restart();
    }

    function go(path: string, record = true): void {
        if (!path || path === cwd)
            return;
        if (record) {
            backStack = backStack.concat([cwd]).slice(-50);
            fwdStack = [];
        }
        cwd = path.length > 1 ? path.replace(/\/+$/, "") : path;
        sel = ({});
        query = "";
        editingPath = false;
    }

    function back(): void {
        if (backStack.length === 0)
            return;
        fwdStack = fwdStack.concat([cwd]);
        const p = backStack[backStack.length - 1];
        backStack = backStack.slice(0, -1);
        go(p, false);
    }

    function forward(): void {
        if (fwdStack.length === 0)
            return;
        backStack = backStack.concat([cwd]);
        const p = fwdStack[fwdStack.length - 1];
        fwdStack = fwdStack.slice(0, -1);
        go(p, false);
    }

    function up(): void {
        if (cwd !== "/")
            go(cwd.slice(0, cwd.lastIndexOf("/")) || "/");
    }

    function open(entry): void {
        if (entry.isDir) {
            go(entry.path);
        } else {
            Quickshell.execDetached(["caelestia", "shell", "media", "open", entry.path]);   // музыка/фото/видео: свой плеер; остальное: xdg-open
        }
    }

    function select(path: string, additive: bool): void {
        const s = additive ? Object.assign({}, sel) : ({});
        if (additive && s[path])
            delete s[path];
        else
            s[path] = true;
        sel = s;
    }

    function copy(cut: bool): void {
        if (selPaths.length === 0)
            return;
        clip = { paths: selPaths.slice(), cut: cut };
        say(cut ? "Вырезано: " + selPaths.length : "Скопировано: " + selPaths.length);
    }

    function paste(): void {
        if (clip.paths.length === 0)
            return;
        const script = 'dst="$1"; mode="$2"; shift 2; for f in "$@"; do b=$(basename "$f"); d="$dst/$b"; n=1; ' + '[ "$(dirname "$f")" = "$dst" ] && [ "$mode" = mv ] && continue; ' + 'while [ -e "$d" ]; do d="$dst/$b ($n)"; n=$((n+1)); done; ' + 'if [ "$mode" = mv ]; then mv -- "$f" "$d"; else cp -r -- "$f" "$d"; fi; done';
        Quickshell.execDetached(["sh", "-c", script, "sh", cwd, clip.cut ? "mv" : "cp"].concat(clip.paths));
        say("Вставлено: " + clip.paths.length);
        if (clip.cut)
            clip = { paths: [], cut: false };
    }

    function urlToPath(u): string {
        return decodeURIComponent(String(u).replace(/^file:\/\//, ""));
    }

    // перенос/копирование списка путей в папку (drag-and-drop внутри и между окнами)
    function transfer(paths: var, dst: string, move: bool): void {
        const list = paths.filter(p => p !== "" && p !== dst && p.slice(0, p.lastIndexOf("/")) !== dst);
        if (list.length === 0)
            return;
        const script = 'dst="$1"; mode="$2"; shift 2; for f in "$@"; do b=$(basename "$f"); d="$dst/$b"; n=1; ' + 'while [ -e "$d" ]; do d="$dst/$b ($n)"; n=$((n+1)); done; ' + 'if [ "$mode" = mv ]; then mv -- "$f" "$d"; else cp -r -- "$f" "$d"; fi; done';
        Quickshell.execDetached(["sh", "-c", script, "sh", dst, move ? "mv" : "cp"].concat(list));
        say((move ? "Перенесено: " : "Скопировано: ") + list.length);
    }

    function dragUrls(path: string): string {
        const ps = sel[path] ? selPaths : [path];
        return ps.map(p => "file://" + encodeURI(p)).join("\r\n");
    }

    property bool dragging: false

    function trash(): void {
        if (selPaths.length === 0 || inTrash)
            return;
        Quickshell.execDetached(["gio", "trash", "--"].concat(selPaths));
        say("В корзину: " + selPaths.length);
        sel = ({});
    }

    function commitDialog(name: string): void {
        name = name.trim();
        if (name === "" || name.indexOf("/") >= 0) {
            say("Такое имя не подходит");
            return;
        }
        if (dialog === "mkdir") {
            Quickshell.execDetached(["mkdir", "-p", "--", cwd + "/" + name]);
        } else if (dialog === "rename" && selPaths.length === 1) {
            const old = selPaths[0];
            Quickshell.execDetached(["mv", "-n", "--", old, old.slice(0, old.lastIndexOf("/")) + "/" + name]);
            sel = ({});
        }
        dialog = "";
    }

    Timer {
        id: toastTimer

        interval: 2200
        onTriggered: root.toast = ""
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        function open(path: string): void {
            if (path)
                root.go(path.replace(/^~/, Paths.home));
            root.shown = true;
        }

        target: "neonexp"
    }

    Variants {
        model: Quickshell.screens

        FloatingWindow {
            id: win

            required property ShellScreen modelData

            title: "neonexp"
            visible: root.shown && modelData === Quickshell.screens[0]
            color: Colours.palette.m3surface
            implicitWidth: 1180
            implicitHeight: 740
            minimumSize: Qt.size(760, 480)
            onClosed: root.shown = false
            onVisibleChanged: {
                if (visible)
                    view.forceActiveFocus();
            }

            Item {
                id: card

                anchors.fill: parent
                focus: true

                // фон окна на всю площадь
                Rectangle {
                    anchors.fill: parent
                    color: Qt.alpha(Colours.palette.m3surface, 0.97)
                }

                // ───── шапка ─────
                Item {
                    id: header

                    x: 18
                    y: 14
                    width: parent.width - 36
                    height: 48

                    Row {
                        id: nav

                        spacing: 6
                        anchors.verticalCenter: parent.verticalCenter

                        NxButton {
                            icon: "arrow_back"
                            enabled: root.backStack.length > 0
                            onActivated: root.back()
                        }
                        NxButton {
                            icon: "arrow_forward"
                            enabled: root.fwdStack.length > 0
                            onActivated: root.forward()
                        }
                        NxButton {
                            icon: "arrow_upward"
                            enabled: root.cwd !== "/"
                            onActivated: root.up()
                        }
                    }

                    // путь
                    Rectangle {
                        id: pathBox

                        anchors.left: nav.right
                        anchors.leftMargin: 12
                        anchors.right: tools.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        height: 40
                        radius: 20
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.07)
                        clip: true

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.editingPath = true;
                                pathInput.text = root.cwd;
                                pathInput.forceActiveFocus();
                                pathInput.selectAll();
                            }
                        }

                        Row {
                            visible: !root.editingPath
                            anchors.verticalCenter: parent.verticalCenter
                            x: 8
                            spacing: 0

                            Repeater {
                                model: root.crumbs

                                Row {
                                    id: crumb

                                    required property var modelData
                                    required property int index

                                    anchors.verticalCenter: parent.verticalCenter

                                    MaterialIcon {
                                        visible: crumb.index > 0
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "chevron_right"
                                        color: Qt.alpha(Colours.palette.m3onSurface, 0.4)
                                    }
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: ct.implicitWidth + 18
                                        height: 30
                                        radius: 15
                                        color: cm.containsMouse || crumbDrop.containsDrag ? Qt.alpha(Colours.palette.m3primary, 0.3) : "transparent"

                                        DropArea {
                                            id: crumbDrop

                                            anchors.fill: parent
                                            keys: ["text/uri-list"]
                                            onDropped: drop => {
                                                const internal = root.dragging;
                                                root.transfer(drop.urls.map(u => root.urlToPath(u)), crumb.modelData.path, internal);
                                                drop.accept(internal ? Qt.MoveAction : Qt.CopyAction);
                                            }
                                        }

                                        Behavior on color {
                                            ColorAnimation {
                                                duration: 120
                                            }
                                        }

                                        StyledText {
                                            id: ct

                                            anchors.centerIn: parent
                                            text: crumb.modelData.label
                                            color: crumb.index === root.crumbs.length - 1 ? Colours.palette.m3primary : Colours.palette.m3onSurface
                                            font.bold: crumb.index === root.crumbs.length - 1
                                        }
                                        MouseArea {
                                            id: cm

                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.go(crumb.modelData.path)
                                        }
                                    }
                                }
                            }
                        }

                        TextInput {
                            id: pathInput

                            visible: root.editingPath
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            verticalAlignment: TextInput.AlignVCenter
                            color: Colours.palette.m3onSurface
                            selectionColor: Colours.palette.m3primary
                            font.pixelSize: 15
                            clip: true
                            onAccepted: {
                                root.go(text.replace(/^~/, Paths.home));
                                view.forceActiveFocus();
                            }
                            Keys.onEscapePressed: {
                                root.editingPath = false;
                                view.forceActiveFocus();
                            }
                        }
                    }

                    Row {
                        id: tools

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        // поиск
                        Rectangle {
                            width: searchInput.activeFocus || root.query !== "" ? 220 : 150
                            height: 40
                            radius: 20
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.07)
                            border.width: searchInput.activeFocus ? 2 : 0
                            border.color: Colours.palette.m3primary

                            Behavior on width {
                                NumberAnimation {
                                    duration: 260
                                    easing.type: Easing.OutCubic
                                }
                            }

                            MaterialIcon {
                                id: sIcon

                                x: 12
                                anchors.verticalCenter: parent.verticalCenter
                                text: "search"
                                color: Qt.alpha(Colours.palette.m3onSurface, 0.6)
                            }
                            TextInput {
                                id: searchInput

                                anchors.left: sIcon.right
                                anchors.leftMargin: 6
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                color: Colours.palette.m3onSurface
                                font.pixelSize: 14
                                clip: true
                                text: root.query
                                onTextChanged: root.query = text
                                Keys.onEscapePressed: {
                                    text = "";
                                    view.forceActiveFocus();
                                }
                                Keys.onReturnPressed: view.forceActiveFocus()

                                StyledText {
                                    visible: searchInput.text === ""
                                    text: "Поиск"
                                    color: Qt.alpha(Colours.palette.m3onSurface, 0.4)
                                }
                            }
                        }
                        NxButton {
                            icon: root.hidden ? "visibility" : "visibility_off"
                            active: root.hidden
                            onActivated: root.hidden = !root.hidden
                        }
                        NxButton {
                            icon: root.listView ? "grid_view" : "view_list"
                            onActivated: root.listView = !root.listView
                        }
                        NxButton {
                            icon: "close"
                            onActivated: root.shown = false
                        }
                    }
                }

                // ───── сайдбар ─────
                Column {
                    id: side

                    x: 18
                    y: header.y + header.height + 14
                    width: 190
                    spacing: 4

                    Repeater {
                        model: root.places

                        Rectangle {
                            id: place

                            required property var modelData
                            required property int index
                            readonly property bool cur: root.cwd === modelData.p

                            width: side.width
                            height: 42
                            radius: cur ? 14 : 21
                            color: placeDrop.containsDrag ? Qt.alpha(Colours.palette.m3primary, 0.4) : cur ? Qt.alpha(Colours.palette.m3primary, 0.22) : pm.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.07) : "transparent"

                            Behavior on color {
                                ColorAnimation {
                                    duration: 140
                                }
                            }
                            Behavior on radius {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutBack
                                }
                            }

                            DropArea {
                                id: placeDrop

                                anchors.fill: parent
                                keys: ["text/uri-list"]
                                onDropped: drop => {
                                    const internal = root.dragging;
                                    root.transfer(drop.urls.map(u => root.urlToPath(u)), place.modelData.p, internal);
                                    drop.accept(internal ? Qt.MoveAction : Qt.CopyAction);
                                }
                            }

                            Stagger {
                                id: pop

                                when: win.visible
                                index: place.index
                                step: 35
                            }
                            opacity: pop.value
                            transform: Translate {
                                x: (1 - pop.value) * -24
                            }

                            MaterialIcon {
                                x: 14
                                anchors.verticalCenter: parent.verticalCenter
                                text: place.modelData.i
                                color: place.cur ? Colours.palette.m3primary : Colours.palette.m3onSurface
                            }
                            StyledText {
                                x: 46
                                anchors.verticalCenter: parent.verticalCenter
                                text: place.modelData.n
                                color: place.cur ? Colours.palette.m3primary : Colours.palette.m3onSurface
                                font.bold: place.cur
                            }
                            MouseArea {
                                id: pm

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.go(place.modelData.p)
                            }
                        }
                    }
                }

                // ───── содержимое ─────
                Rectangle {
                    id: content

                    x: side.x + side.width + 14
                    y: side.y
                    width: parent.width - x - 18
                    height: parent.height - y - 74
                    radius: 24
                    color: Qt.alpha(Colours.palette.m3onSurface, 0.05)
                    clip: true

                    FileSystemModel {
                        id: fsm

                        path: root.cwd
                        showHidden: root.hidden
                        watchChanges: true
                        nameFilters: root.query !== "" ? [`*${root.query}*`] : []
                    }

                    DropArea {
                        anchors.fill: parent
                        keys: ["text/uri-list"]
                        onDropped: drop => {
                            const internal = root.dragging;
                            root.transfer(drop.urls.map(u => root.urlToPath(u)), root.cwd, internal);
                            drop.accept(internal ? Qt.MoveAction : Qt.CopyAction);
                        }
                    }

                    // пусто
                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        opacity: view.count === 0 ? 1 : 0
                        scale: view.count === 0 ? 1 : 0.8

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }

                        MaterialIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.query !== "" ? "search_off" : "folder_off"
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.35)
                            fontStyle: Tokens.font.icon.builders.extraLarge.scale(2.4).build()
                        }
                        StyledText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.query !== "" ? "Ничего не нашлось" : "Тут пусто"
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.5)
                        }
                    }

                    GridView {
                        id: view

                        readonly property real cw: root.listView ? width - 20 : 128

                        anchors.fill: parent
                        anchors.margins: 10
                        cellWidth: root.listView ? width : Math.floor(width / Math.max(1, Math.floor(width / 128)))
                        cellHeight: root.listView ? 46 : 118
                        clip: true
                        focus: true
                        currentIndex: -1
                        model: fsm

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 150
                            }
                        }

                        function cur() {
                            return currentIndex >= 0 && currentIndex < count ? fsm.entries[currentIndex] : null;
                        }

                        function selectCurrent(additive) {
                            const e = cur();
                            if (e)
                                root.select(e.path, additive);
                        }

                        Keys.onPressed: e => {
                            const ctrl = e.modifiers & Qt.ControlModifier;
                            const entry = cur();
                            if (e.key === Qt.Key_Escape) {
                                if (root.dialog !== "")
                                    root.dialog = "";
                                else if (root.selPaths.length > 0)
                                    root.sel = ({});
                            } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                                if (entry)
                                    root.open(entry);
                            } else if (e.key === Qt.Key_Backspace || (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier))) {
                                root.up();
                            } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
                                root.forward();
                            } else if (e.key === Qt.Key_Space) {
                                selectCurrent(true);
                            } else if (e.key === Qt.Key_Delete) {
                                root.trash();
                            } else if (e.key === Qt.Key_F2) {
                                if (root.selPaths.length === 1)
                                    root.dialog = "rename";
                            } else if (ctrl && e.key === Qt.Key_C) {
                                root.copy(false);
                            } else if (ctrl && e.key === Qt.Key_X) {
                                root.copy(true);
                            } else if (ctrl && e.key === Qt.Key_V) {
                                root.paste();
                            } else if (ctrl && e.key === Qt.Key_A) {
                                const s = {};
                                for (const x of fsm.entries)
                                    s[x.path] = true;
                                root.sel = s;
                            } else if (ctrl && e.key === Qt.Key_H) {
                                root.hidden = !root.hidden;
                            } else if (ctrl && e.key === Qt.Key_L) {
                                pathBox.children[0].clicked(null);
                            } else if (ctrl && e.key === Qt.Key_F) {
                                searchInput.forceActiveFocus();
                            } else if (ctrl && e.key === Qt.Key_N) {
                                root.dialog = "mkdir";
                            } else if (e.text.length === 1 && !ctrl && e.text.trim() !== "") {
                                searchInput.forceActiveFocus();
                                searchInput.text += e.text;
                            } else {
                                return;
                            }
                            e.accepted = true;
                        }

                        StyledScrollBar.vertical: StyledScrollBar {
                            flickable: view
                        }

                        delegate: Item {
                            id: it

                            required property int index
                            required property FileSystemEntry modelData
                            readonly property bool picked: !!root.sel[modelData.path]
                            readonly property bool cutting: root.clip.cut && root.clip.paths.includes(modelData.path)

                            width: view.cellWidth
                            height: view.cellHeight

                            Item {
                                id: dragHandle

                                Drag.active: ma.drag.active
                                Drag.dragType: Drag.Automatic
                                Drag.supportedActions: Qt.CopyAction | Qt.MoveAction
                                Drag.proposedAction: Qt.MoveAction
                                Drag.mimeData: ({ "text/uri-list": root.dragUrls(it.modelData.path) })
                                Drag.onDragStarted: {
                                    root.dragging = true;
                                    if (!root.sel[it.modelData.path])
                                        root.sel = Object.fromEntries([[it.modelData.path, true]]);
                                }
                                Drag.onDragFinished: root.dragging = false
                            }

                            DropArea {
                                id: dropDir

                                anchors.fill: parent
                                enabled: it.modelData.isDir
                                keys: ["text/uri-list"]
                                onDropped: drop => {
                                    const internal = root.dragging;
                                    root.transfer(drop.urls.map(u => root.urlToPath(u)), it.modelData.path, internal);
                                    drop.accept(internal ? Qt.MoveAction : Qt.CopyAction);
                                }
                            }

                            Stagger {
                                id: ap

                                when: win.visible
                                index: Math.min(it.index, 14)
                                step: 22
                                duration: 380
                                overshoot: 1
                            }

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 3
                                radius: it.picked || ma.containsMouse || dropDir.containsDrag ? 18 : 14
                                color: dropDir.containsDrag ? Qt.alpha(Colours.palette.m3primary, 0.4) : it.picked ? Qt.alpha(Colours.palette.m3primary, 0.26) : ma.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.08) : "transparent"
                                border.width: dropDir.containsDrag ? 3 : view.currentIndex === it.index && view.activeFocus ? 2 : 0
                                border.color: Colours.palette.m3primary
                                opacity: ap.value * (it.cutting ? 0.45 : 1)
                                scale: (0.85 + 0.15 * ap.value) * (ma.pressed ? 0.96 : 1)

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 130
                                    }
                                }
                                Behavior on radius {
                                    NumberAnimation {
                                        duration: 180
                                        easing.type: Easing.OutBack
                                    }
                                }
                                Behavior on scale {
                                    SpringAnimation {
                                        spring: 8
                                        damping: 0.45
                                    }
                                }

                                CachingIconImage {
                                    id: ico

                                    x: root.listView ? 12 : (parent.width - width) / 2
                                    y: root.listView ? (parent.height - height) / 2 : 10
                                    implicitSize: root.listView ? 30 : 64

                                    Component.onCompleted: {
                                        const f = it.modelData;
                                        if (f.isImage)
                                            source = Qt.resolvedUrl(f.path);
                                        else if (f.isDir)
                                            source = Quickshell.iconPath(`folder-${f.name.toLowerCase()}`, Quickshell.iconPath("inode-directory"));
                                        else
                                            source = Quickshell.iconPath(f.mimeType.replace("/", "-"), "application-x-zerosize");
                                    }
                                }
                                StyledText {
                                    x: root.listView ? 56 : 6
                                    y: root.listView ? (parent.height - height) / 2 : ico.y + ico.height + 6
                                    width: root.listView ? parent.width - 56 - 120 : parent.width - 12
                                    horizontalAlignment: root.listView ? Text.AlignLeft : Text.AlignHCenter
                                    elide: Text.ElideMiddle
                                    maximumLineCount: root.listView ? 1 : 2
                                    wrapMode: root.listView ? Text.NoWrap : Text.WrapAtWordBoundaryOrAnywhere
                                    text: it.modelData.name
                                    color: it.picked ? Colours.palette.m3primary : Colours.palette.m3onSurface
                                }
                                StyledText {
                                    visible: root.listView
                                    anchors.right: parent.right
                                    anchors.rightMargin: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: it.modelData.isDir ? "папка" : root.human(it.modelData.size)
                                    color: Qt.alpha(Colours.palette.m3onSurface, 0.5)
                                    font.pixelSize: 13
                                }

                                MouseArea {
                                    id: ma

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: Qt.PointingHandCursor
                                    drag.target: dragHandle
                                    drag.threshold: 12
                                    onPressed: {
                                        view.currentIndex = it.index;
                                        view.forceActiveFocus();
                                    }
                                    onClicked: e => {
                                        if (e.button === Qt.RightButton)
                                            root.sel = Object.fromEntries([[it.modelData.path, true]]);
                                        else
                                            root.select(it.modelData.path, e.modifiers & Qt.ControlModifier);
                                    }
                                    onDoubleClicked: root.open(it.modelData)
                                }
                            }
                        }

                        add: Transition {
                            NumberAnimation {
                                properties: "opacity,scale"
                                from: 0
                                to: 1
                                duration: 240
                            }
                        }
                        displaced: Transition {
                            NumberAnimation {
                                properties: "x,y"
                                duration: 260
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }

                // ───── нижняя панель ─────
                Item {
                    x: content.x
                    y: content.y + content.height + 12
                    width: content.width
                    height: 48

                    StyledText {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - actions.width - 24
                        elide: Text.ElideRight
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.6)
                        font.pixelSize: 13
                        text: root.toast !== "" ? root.toast : root.selPaths.length > 0 ? `Выбрано: ${root.selPaths.length} из ${view.count}` : `Элементов: ${view.count}  ·  Ctrl+C/X/V, F2, Del, Ctrl+N, Ctrl+L · тащи файлы мышью`
                    }

                    Row {
                        id: actions

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        NxButton {
                            icon: "create_new_folder"
                            onActivated: root.dialog = "mkdir"
                        }
                        NxButton {
                            icon: "content_copy"
                            enabled: root.selPaths.length > 0
                            onActivated: root.copy(false)
                        }
                        NxButton {
                            icon: "content_cut"
                            enabled: root.selPaths.length > 0
                            onActivated: root.copy(true)
                        }
                        NxButton {
                            icon: "content_paste"
                            enabled: root.clip.paths.length > 0
                            onActivated: root.paste()
                        }
                        NxButton {
                            icon: "edit"
                            enabled: root.selPaths.length === 1
                            onActivated: root.dialog = "rename"
                        }
                        NxButton {
                            icon: "delete"
                            enabled: root.selPaths.length > 0 && !root.inTrash
                            danger: true
                            onActivated: root.trash()
                        }
                    }
                }

                // ───── диалог имени ─────
                Rectangle {
                    anchors.fill: parent
                    color: Qt.alpha(Colours.palette.m3scrim, 0.45)
                    visible: opacity > 0
                    opacity: root.dialog !== "" ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 160
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.dialog = "";
                            view.forceActiveFocus();
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 380
                        height: 150
                        radius: 28
                        color: Colours.palette.m3surfaceContainerHigh
                        scale: root.dialog !== "" ? 1 : 0.85

                        Behavior on scale {
                            NumberAnimation {
                                duration: 280
                                easing.type: Easing.OutBack
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                        }

                        StyledText {
                            x: 24
                            y: 20
                            text: root.dialog === "mkdir" ? "Новая папка" : "Переименовать"
                            font.pixelSize: 18
                            font.bold: true
                        }
                        Rectangle {
                            x: 24
                            y: 62
                            width: parent.width - 48
                            height: 44
                            radius: 22
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.08)
                            border.width: 2
                            border.color: Colours.palette.m3primary

                            TextInput {
                                id: nameInput

                                anchors.fill: parent
                                anchors.leftMargin: 18
                                anchors.rightMargin: 18
                                verticalAlignment: TextInput.AlignVCenter
                                color: Colours.palette.m3onSurface
                                selectionColor: Colours.palette.m3primary
                                font.pixelSize: 15
                                clip: true
                                onAccepted: {
                                    root.commitDialog(text);
                                    view.forceActiveFocus();
                                }
                                Keys.onEscapePressed: {
                                    root.dialog = "";
                                    view.forceActiveFocus();
                                }

                                Connections {
                                    function onDialogChanged() {
                                        if (root.dialog === "") {
                                            return;
                                        }
                                        nameInput.text = root.dialog === "rename" && root.selPaths.length === 1 ? root.selPaths[0].split("/").pop() : "";
                                        nameInput.forceActiveFocus();
                                        nameInput.selectAll();
                                    }

                                    target: root
                                }
                            }
                        }
                        StyledText {
                            x: 28
                            y: 116
                            text: "Enter — готово, Esc — отмена"
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.5)
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }

    function human(bytes: real): string {
        if (bytes < 1024)
            return bytes + " Б";
        const u = ["КБ", "МБ", "ГБ", "ТБ"];
        let v = bytes / 1024, i = 0;
        while (v >= 1024 && i < u.length - 1) {
            v /= 1024;
            i++;
        }
        return v.toFixed(v < 10 ? 1 : 0) + " " + u[i];
    }

    // круглая кнопка-иконка; при нажатии «пружинит» и становится квадратнее
    component NxButton: Rectangle {
        id: btn

        property string icon
        property bool active: false
        property bool danger: false

        signal activated

        width: 40
        height: 40
        radius: mouse.pressed ? 12 : 20
        opacity: enabled ? 1 : 0.35
        scale: mouse.pressed ? 0.9 : 1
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

        MaterialIcon {
            anchors.centerIn: parent
            text: btn.icon
            color: btn.danger && mouse.containsMouse ? Colours.palette.m3error : btn.active ? Colours.palette.m3primary : Colours.palette.m3onSurface
        }
        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            enabled: btn.enabled
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                btn.activated();
                view.forceActiveFocus();
            }
        }
    }
}

// Редактор конфигов north.OS: список главных конфигов, правка прямо в окне, автобэкап перед сохранением,
// откат к последней копии и «применить» (перезагрузка Hyprland / kitty). IPC: `caelestia shell confed toggle`.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.modules.northling
import qs.services
import qs.utils

Scope {
    id: root

    property bool shown: false
    property int current: 0
    property bool dirty: false
    property string toast: ""
    property string loadedText: ""

    readonly property string cfg: Paths.home + "/.config"
    readonly property string backupDir: Paths.home + "/.local/share/northling/backups"
    readonly property var files: [
        { n: "Hyprland", i: "window", p: cfg + "/hypr/hyprland.lua", apply: ["hyprctl", "reload"], hint: "Бинды, правила окон, анимации" },
        { n: "Оболочка", i: "dashboard", p: cfg + "/caelestia/shell.json", apply: null, hint: "Панель, виджеты, погода (применяется на лету)" },
        { n: "north.OS", i: "palette", p: cfg + "/northling/northling.json", apply: ["northling", "shell", "restart"], hint: "Текущий скин и настройки north.OS" },
        { n: "Kitty", i: "terminal", p: cfg + "/kitty/kitty.conf", apply: ["pkill", "-USR1", "kitty"], hint: "Терминал" },
        { n: "Zsh", i: "code", p: Paths.home + "/.zshrc", apply: null, hint: "Оболочка командной строки (нужен новый терминал)" },
        { n: "Fastfetch", i: "info", p: cfg + "/fastfetch/config.jsonc", apply: null, hint: "Инфо о системе в терминале" },
        { n: "GTK 3", i: "tune", p: cfg + "/gtk-3.0/settings.ini", apply: null, hint: "Тема приложений GTK" }
    ]
    readonly property var file: files[current]

    function say(t: string): void {
        toast = t;
        toastT.restart();
    }

    function stamp(): string {
        const d = new Date();
        const p = n => (n < 10 ? "0" : "") + n;
        return `${d.getFullYear()}${p(d.getMonth() + 1)}${p(d.getDate())}-${p(d.getHours())}${p(d.getMinutes())}${p(d.getSeconds())}`;
    }

    function backupName(): string {
        return file.p.split("/").pop();
    }

    function save(text: string): void {
        // копия старой версии, затем запись
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && [ -f "$2" ] && cp -- "$2" "$1/$3.$4.bak"; true', "sh", backupDir, file.p, backupName(), stamp()]);
        fv.setText(text);
        loadedText = text;
        dirty = false;
        say("Сохранено, старая версия в бэкапах");
    }

    function restore(): void {
        restoreProc.command = ["sh", "-c", 'f=$(ls -t "$1/$3."*.bak 2>/dev/null | head -1); [ -n "$f" ] && cp -- "$2" "$1/$3.before-restore.bak" 2>/dev/null; [ -n "$f" ] && cp -- "$f" "$2" && echo ok', "sh", backupDir, file.p, backupName()];
        restoreProc.running = true;
    }

    Timer {
        id: toastT

        interval: 2600
        onTriggered: root.toast = ""
    }

    Process {
        id: restoreProc

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() === "ok") {
                    fv.reload();
                    root.say("Откатил к последней копии");
                } else {
                    root.say("Бэкапов пока нет");
                }
            }
        }
    }

    FileView {
        id: fv

        path: root.shown ? root.file.p : ""
        blockLoading: true
        onLoaded: {
            root.loadedText = text();
            root.dirty = false;
        }
        onLoadFailed: root.loadedText = "# файла ещё нет — напиши и сохрани, он создастся\n"
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        target: "confed"
    }

    Variants {
        model: Quickshell.screens

        AppWindow {
            id: win

            required property ShellScreen modelData

            visible: root.shown && modelData === Quickshell.screens[0]
            heading: "Конфиги"
            icon: "edit_document"
            onCloseRequested: root.shown = false
            implicitWidth: 1100
            implicitHeight: 720

            headerExtra: [
                AppButton {
                    icon: "undo"
                    label: "Откатить"
                    onActivated: root.restore()
                },
                AppButton {
                    icon: "play_arrow"
                    label: "Применить"
                    enabled: root.file.apply !== null
                    onActivated: {
                        Quickshell.execDetached(root.file.apply);
                        root.say("Применено");
                    }
                },
                AppButton {
                    icon: "save"
                    label: "Сохранить"
                    active: root.dirty
                    enabled: root.dirty
                    onActivated: root.save(editor.text)
                }
            ]

            Column {
                id: side

                width: 200
                spacing: 4

                Repeater {
                    model: root.files

                    Rectangle {
                        id: it

                        required property var modelData
                        required property int index
                        readonly property bool cur: root.current === index

                        width: side.width
                        height: 46
                        radius: cur ? 14 : 23
                        color: cur ? Qt.alpha(Colours.palette.m3primary, 0.22) : im.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.07) : "transparent"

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

                        Stagger {
                            id: pop

                            when: win.visible
                            index: it.index
                            step: 35
                        }
                        opacity: pop.value
                        transform: Translate {
                            x: (1 - pop.value) * -24
                        }

                        MaterialIcon {
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            text: it.modelData.i
                            color: it.cur ? Colours.palette.m3primary : Colours.palette.m3onSurface
                        }
                        StyledText {
                            x: 46
                            anchors.verticalCenter: parent.verticalCenter
                            text: it.modelData.n
                            font.bold: it.cur
                            color: it.cur ? Colours.palette.m3primary : Colours.palette.m3onSurface
                        }
                        MouseArea {
                            id: im

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.dirty)
                                    root.say("Есть несохранённые правки: сохрани или откати");
                                else
                                    root.current = it.index;
                            }
                        }
                    }
                }
            }

            Rectangle {
                x: side.width + 14
                width: parent.width - x
                height: parent.height - 30
                radius: 24
                color: Qt.alpha(Colours.palette.m3onSurface, 0.05)
                clip: true

                StyledText {
                    x: 20
                    y: 12
                    text: `${root.file.p.replace(Paths.home, "~")}  ·  ${root.file.hint}${root.dirty ? "  ·  изменено" : ""}`
                    color: root.dirty ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.6)
                    font.pixelSize: 12
                }
                Flickable {
                    id: flick

                    x: 12
                    y: 40
                    width: parent.width - 24
                    height: parent.height - 52
                    contentWidth: editor.width
                    contentHeight: editor.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    function ensureVisible(r) {
                        if (contentY >= r.y)
                            contentY = r.y;
                        else if (contentY + height <= r.y + r.height)
                            contentY = r.y + r.height - height;
                    }

                    TextEdit {
                        id: editor

                        width: Math.max(flick.width, implicitWidth)
                        height: Math.max(flick.height, implicitHeight)
                        text: root.loadedText
                        color: Colours.palette.m3onSurface
                        selectionColor: Colours.palette.m3primary
                        selectedTextColor: Colours.palette.m3onPrimary
                        font.family: "monospace"
                        font.pixelSize: 14
                        wrapMode: TextEdit.NoWrap
                        tabStopDistance: 32
                        selectByMouse: true
                        onTextChanged: root.dirty = text !== root.loadedText
                        onCursorRectangleChanged: flick.ensureVisible(cursorRectangle)
                        Keys.onPressed: e => {
                            if ((e.modifiers & Qt.ControlModifier) && e.key === Qt.Key_S) {
                                root.save(text);
                                e.accepted = true;
                            }
                        }
                    }
                }
            }

            StyledText {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                text: root.toast !== "" ? root.toast : "Ctrl+S: сохранить · перед записью старая версия уходит в ~/.local/share/northling/backups"
                color: Qt.alpha(Colours.palette.m3onSurface, 0.55)
                font.pixelSize: 12
            }
        }
    }
}

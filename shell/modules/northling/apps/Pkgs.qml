// Менеджер пакетов north.OS: поиск по репозиториям и AUR, установленные, обновления.
// Действия, требующие пароля (sudo), идут в терминале kitty. IPC: `caelestia shell pkgs toggle`.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.modules.northling
import qs.services

Scope {
    id: root

    property bool shown: false
    property string tab: "search"        // search | installed | updates
    property string query: ""
    property var items: []
    property int selected: -1
    property bool busy: false
    property string toast: ""

    readonly property var cur: selected >= 0 && selected < items.length ? items[selected] : null

    function term(script: string): void {
        Quickshell.execDetached(["kitty", "--title", "north.OS pkg", "sh", "-c", script + '; echo; printf "Готово. Enter, чтобы закрыть… "; read _']);
    }

    function installer(): string {
        return "$(command -v paru || command -v yay || echo 'sudo pacman')";
    }

    function load(): void {
        selected = -1;
        items = [];
        busy = true;
        if (tab === "search") {
            if (query.trim().length < 2) {
                busy = false;
                return;
            }
            lister.command = ["sh", "-c", 'q="$1"; if command -v paru >/dev/null; then paru -Ss --color never -- "$q"; else pacman -Ss --color never -- "$q"; fi', "sh", query.trim()];
        } else if (tab === "installed") {
            lister.command = ["sh", "-c", "pacman -Qe --color never | sed 's/^/local\\//'"];
        } else {
            lister.command = ["sh", "-c", "(checkupdates 2>/dev/null || pacman -Qu --color never) | sed 's/^/local\\//'"];
        }
        lister.running = true;
    }

    function parse(text: string): var {
        const out = [];
        let last = null;
        for (const line of text.split("\n")) {
            if (line === "")
                continue;
            if (/^\s/.test(line)) {
                if (last)
                    last.desc = line.trim();
                continue;
            }
            const m = line.match(/^(\S+?)\/(\S+)\s+(\S+(?:\s+->\s+\S+)?)(.*)$/);
            if (!m)
                continue;
            last = {
                repo: m[1],
                name: m[2],
                ver: m[3],
                installed: /\[(installed|установлен)/i.test(m[4]) || m[1] === "local",
                desc: ""
            };
            out.push(last);
        }
        return out;
    }

    Timer {
        id: debounce

        interval: 450
        onTriggered: root.load()
    }

    Process {
        id: lister

        stdout: StdioCollector {
            onStreamFinished: {
                root.items = root.parse(text).slice(0, 300);
                root.busy = false;
            }
        }
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
            if (root.shown && root.tab !== "search")
                root.load();
        }

        target: "pkgs"
    }

    onTabChanged: load()

    Variants {
        model: Quickshell.screens

        AppWindow {
            id: win

            required property ShellScreen modelData

            visible: root.shown && modelData === Quickshell.screens[0]
            heading: "Пакеты"
            icon: "deployed_code"
            onCloseRequested: root.shown = false
            implicitWidth: 960
            implicitHeight: 700

            headerExtra: [
                AppButton {
                    icon: "search"
                    label: "Поиск"
                    active: root.tab === "search"
                    onActivated: root.tab = "search"
                },
                AppButton {
                    icon: "inventory_2"
                    label: "Установлено"
                    active: root.tab === "installed"
                    onActivated: root.tab = "installed"
                },
                AppButton {
                    icon: "system_update"
                    label: "Обновления"
                    active: root.tab === "updates"
                    onActivated: root.tab = "updates"
                }
            ]

            Row {
                id: bar

                width: parent.width
                height: 40
                spacing: 8

                Rectangle {
                    width: parent.width - actions.width - 8
                    height: 40
                    radius: 20
                    color: Qt.alpha(Colours.palette.m3onSurface, 0.07)
                    border.width: sIn.activeFocus ? 2 : 0
                    border.color: Colours.palette.m3primary
                    opacity: root.tab === "search" ? 1 : 0.4

                    MaterialIcon {
                        id: sIc

                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "search"
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.6)
                    }
                    TextInput {
                        id: sIn

                        anchors.left: sIc.right
                        anchors.leftMargin: 6
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        color: Colours.palette.m3onSurface
                        font.pixelSize: 14
                        clip: true
                        readOnly: root.tab !== "search"
                        onTextChanged: {
                            root.query = text;
                            if (root.tab === "search")
                                debounce.restart();
                        }
                        onAccepted: root.load()

                        StyledText {
                            visible: sIn.text === ""
                            text: root.tab === "search" ? "Название пакета (репозитории + AUR)" : "Поиск работает на вкладке «Поиск»"
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.4)
                        }
                    }
                }
                Row {
                    id: actions

                    spacing: 6

                    AppButton {
                        icon: "download"
                        label: "Поставить"
                        enabled: root.cur !== null && !root.cur.installed
                        onActivated: root.term(`${root.installer()} -S -- ${root.cur.name}`)
                    }
                    AppButton {
                        icon: "delete"
                        label: "Удалить"
                        danger: true
                        enabled: root.cur !== null && root.cur.installed
                        onActivated: root.term(`sudo pacman -Rns -- ${root.cur.name}`)
                    }
                    AppButton {
                        icon: "upgrade"
                        label: "Обновить всё"
                        onActivated: root.term(`${root.installer()} -Syu`)
                    }
                }
            }

            Rectangle {
                y: bar.height + 12
                width: parent.width
                height: parent.height - y - 26
                radius: 24
                color: Qt.alpha(Colours.palette.m3onSurface, 0.05)
                clip: true

                Column {
                    anchors.centerIn: parent
                    visible: root.items.length === 0
                    spacing: 8

                    MaterialIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.busy ? "hourglass_top" : root.tab === "updates" ? "task_alt" : "deployed_code"
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.35)
                        fontStyle: Tokens.font.icon.builders.extraLarge.scale(2).build()
                    }
                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.5)
                        text: root.busy ? "Ищу…" : root.tab === "updates" ? "Всё свежее" : root.tab === "search" ? "Введи название пакета" : "Пусто"
                    }
                }

                ListView {
                    anchors.fill: parent
                    anchors.margins: 8
                    model: root.items
                    clip: true
                    spacing: 3
                    cacheBuffer: 600

                    delegate: Rectangle {
                        id: row

                        required property var modelData
                        required property int index
                        readonly property bool picked: root.selected === index

                        width: ListView.view.width
                        height: 62
                        radius: picked || rm.containsMouse ? 18 : 12
                        color: picked ? Qt.alpha(Colours.palette.m3primary, 0.24) : rm.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.08) : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }
                        Behavior on radius {
                            NumberAnimation {
                                duration: 180
                            }
                        }

                        Stagger {
                            id: st

                            when: win.visible
                            index: Math.min(row.index, 10)
                            step: 25
                        }
                        opacity: st.value

                        StyledText {
                            id: nm

                            x: 16
                            y: 8
                            text: row.modelData.name
                            font.bold: true
                            color: row.picked ? Colours.palette.m3primary : Colours.palette.m3onSurface
                        }
                        StyledText {
                            anchors.left: nm.right
                            anchors.leftMargin: 10
                            y: 10
                            text: `${row.modelData.repo}  ·  ${row.modelData.ver}`
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.5)
                            font.pixelSize: 12
                        }
                        Rectangle {
                            visible: row.modelData.installed && root.tab === "search"
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            y: 8
                            width: ib.implicitWidth + 18
                            height: 22
                            radius: 11
                            color: Qt.alpha(Colours.palette.m3primary, 0.25)

                            StyledText {
                                id: ib

                                anchors.centerIn: parent
                                text: "установлен"
                                color: Colours.palette.m3primary
                                font.pixelSize: 11
                            }
                        }
                        StyledText {
                            x: 16
                            y: 34
                            width: parent.width - 32
                            elide: Text.ElideRight
                            text: row.modelData.desc
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.7)
                            font.pixelSize: 13
                        }
                        MouseArea {
                            id: rm

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.selected = row.picked ? -1 : row.index
                        }
                    }
                }
            }

            StyledText {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                text: `${root.items.length} пакетов  ·  установка и удаление откроют терминал (нужен пароль)`
                color: Qt.alpha(Colours.palette.m3onSurface, 0.55)
                font.pixelSize: 12
            }
        }
    }
}

// Шпаргалка по горячим клавишам на весь экран: Super+/ или `caelestia shell northling cheatsheet`.
// Задумка из end-4/dots-hyprland (GPL-3.0), код свой. Список клавиш написан руками по hyprland.lua.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.modules.northling
import qs.services

Scope {
    id: root

    property bool shown: false

    readonly property var groups: [
        {
            title: "Программы",
            icon: "apps",
            keys: [["Super + Q", "терминал"], ["Super + E", "файлы (neonexp)"], ["Super + Shift + E", "Dolphin"], ["Super + R", "лаунчер и действия (>)"], ["Super + V", "буфер обмена"], ["Super + T", "следующий скин"], ["Super + I", "настройки"], ["Super + W", "выбор обоев"], ["Super + B", "большой плеер"], ["Super + =", "калькулятор"], ["Super + Ctrl + Esc", "монитор системы"], ["Super + Ctrl + P", "пакеты"], ["Super + Ctrl + C", "редактор конфигов"]]
        },
        {
            title: "Окна",
            icon: "web_asset",
            keys: [["Super + C", "закрыть окно"], ["Super + F", "на весь экран"], ["Super + Space", "плавающее / обычное"], ["Super + J", "сменить раскладку окон"], ["Super + стрелки", "переключить фокус"], ["Super + ЛКМ", "таскать окно"], ["Super + ПКМ", "менять размер"]]
        },
        {
            title: "Рабочие столы",
            icon: "grid_view",
            keys: [["Super + 1…9", "перейти на стол"], ["Super + Shift + 1…9", "отправить окно на стол"], ["Super + колесо", "листать столы"], ["Super + Tab", "обзор столов с окнами"], ["Super + S", "потайной стол"], ["Super + Shift + S", "спрятать окно туда"]]
        },
        {
            title: "Панели",
            icon: "dashboard",
            keys: [["Super + A", "дашборд и плеер"], ["Super + N", "уведомления"], ["Super + U", "быстрые кнопки"], ["Super + K", "показать все панели"], ["Super + /", "эта шпаргалка"]]
        },
        {
            title: "Система",
            icon: "settings_power",
            keys: [["Super + L", "заблокировать"], ["Ctrl + Alt + Del", "меню выключения"], ["Super + G", "игровой режим"], ["Super + M", "выйти из сессии"], ["Print", "скриншот области"], ["Shift + Print", "скриншот всего экрана"]]
        }
    ]

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        target: "cheatsheet"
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
            WlrLayershell.namespace: "northling-cheatsheet"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Colours.palette.m3scrim, 0.62)
                opacity: win.visible ? 1 : 0
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.shown = false
            }

            Item {
                anchors.fill: parent
                focus: win.visible
                Keys.onEscapePressed: root.shown = false
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Slash || e.key === Qt.Key_Q)
                        root.shown = false;
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 22
                    scale: win.visible ? 1 : 0.94

                    Behavior on scale {
                        NumberAnimation {
                            duration: 220
                            easing.type: Easing.OutCubic
                        }
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Горячие клавиши"
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.title.builders.large.weight(Font.Black).build()
                    }

                    Flow {
                        width: Math.min(win.width - 120, 1260)
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 16

                        Repeater {
                            model: root.groups

                            Rectangle {
                                id: card

                                required property var modelData
                                required property int index

                                Stagger {
                                    id: pop

                                    when: win.visible
                                    index: card.index
                                    step: 70
                                }

                                opacity: pop.value
                                scale: 0.85 + 0.15 * pop.value
                                transform: Translate {
                                    y: (1 - pop.value) * 40
                                }

                                width: 400
                                height: list.height + 64
                                radius: 26
                                color: Qt.alpha(Colours.palette.m3surface, 0.82)
                                border.width: 1
                                border.color: Qt.alpha(Colours.palette.m3onSurface, 0.12)

                                Row {
                                    x: 20
                                    y: 14
                                    spacing: 8

                                    MaterialIcon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: card.modelData.icon
                                        color: Colours.palette.m3primary
                                        fill: 1
                                    }
                                    StyledText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: card.modelData.title
                                        color: Colours.palette.m3primary
                                        font: Tokens.font.label.builders.large.weight(Font.Bold).build()
                                    }
                                }

                                Column {
                                    id: list

                                    x: 20
                                    y: 50
                                    width: parent.width - 40
                                    spacing: 7

                                    Repeater {
                                        model: card.modelData.keys

                                        Row {
                                            id: line

                                            required property var modelData

                                            width: list.width
                                            spacing: 10

                                            Rectangle {
                                                width: 166
                                                height: 26
                                                radius: 9
                                                color: Qt.alpha(Colours.palette.m3onSurface, 0.1)

                                                StyledText {
                                                    anchors.centerIn: parent
                                                    text: line.modelData[0]
                                                    color: Colours.palette.m3onSurface
                                                    font: Tokens.font.label.builders.medium.weight(Font.Bold).build()
                                                }
                                            }
                                            StyledText {
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: parent.width - 176
                                                text: line.modelData[1]
                                                color: Colours.palette.m3onSurfaceVariant
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Esc или клик мимо, чтобы закрыть"
                        color: Colours.palette.m3outline
                    }
                }
            }
        }
    }
}

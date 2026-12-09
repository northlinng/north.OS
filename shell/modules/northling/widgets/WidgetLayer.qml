// Рабочий стол с виджетами. Правая кнопка по пустому месту — меню: что показывать.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.modules.northling

Item {
    id: root

    required property ShellScreen screen
    required property Item backdrop

    // виджеты только на главном мониторе: счётчики и напоминалки не должны двоиться
    readonly property bool primary: screen === Quickshell.screens[0]
    readonly property bool covered: (Hypr.monitorFor(screen)?.activeWorkspace?.lastIpcObject?.windows ?? 0) > 0
    // на маленьких экранах всё уменьшается целиком
    readonly property real uiScale: Math.max(0.6, Math.min(1, height / 1080, width / 1920))

    visible: primary && Store.ready

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton | Qt.LeftButton
        onPressed: e => {
            if (e.button === Qt.RightButton) {
                menu.x = Math.min(e.x / root.uiScale, area.width - menu.width - 8);
                menu.y = Math.min(e.y / root.uiScale, area.height - menu.height - 8);
                menu.open = true;
            } else {
                menu.open = false;
                area.forceActiveFocus();
                e.accepted = false; // дальше клик получает живая сцена
            }
        }
    }

    Item {
        id: area

        width: root.width / root.uiScale
        height: root.height / root.uiScale - 72 // над панелью
        scale: root.uiScale
        transformOrigin: Item.TopLeft

        component Slot: Loader {
            id: slot

            required property string widget
            property real cardX
            property real cardY
            property real cardWidth: 340
            property Component body

            z: (item as Item)?.z ?? 0
            active: root.primary && Store.ready && Store.enabled(widget)
            sourceComponent: Card {
                cardId: slot.widget
                title: Store.catalog.find(w => w.id === slot.widget).title
                icon: Store.catalog.find(w => w.id === slot.widget).icon
                backdrop: root.backdrop
                bounds: area
                uiScale: root.uiScale
                defaultX: slot.cardX
                defaultY: slot.cardY
                width: slot.cardWidth

                Loader {
                    width: parent.width
                    sourceComponent: slot.body
                }
            }
        }

        // По умолчанию всё слева: на обоях «Классики» там небо, а герои справа
        Slot {
            widget: "clock"
            cardX: 28
            cardY: 28
            body: Component {
                ClockWidget {}
            }
        }
        Slot {
            widget: "session"
            cardX: 28
            cardY: 292
            body: Component {
                SessionWidget {}
            }
        }
        Slot {
            widget: "weather"
            cardX: 384
            cardY: 28
            body: Component {
                WeatherWidget {}
            }
        }
        Slot {
            widget: "stats"
            cardX: 28
            cardY: 600
            body: Component {
                StatsWidget {}
            }
        }
        Slot {
            widget: "sand"
            cardX: 384
            cardY: 272
            body: Component {
                SandWidget {
                    running: !root.covered && !GameMode.enabled
                }
            }
        }
        Slot {
            widget: "quote"
            cardX: 384
            cardY: area.height - 180
            cardWidth: 520
            body: Component {
                QuoteWidget {}
            }
        }
        Slot {
            widget: "notes"
            cardX: area.width - 368
            cardY: 28
            body: Component {
                NotesWidget {}
            }
        }
        Slot {
            widget: "pop"
            cardX: area.width - 368
            cardY: 330
            body: Component {
                PopWidget {}
            }
        }

        WidgetMenu {
            id: menu

            z: 50
        }
    }
}

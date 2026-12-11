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

        // колонки складываются по настоящей высоте: выключенный виджет не оставляет дыру
        function below(slot: Loader, fallback: real): real {
            const card = slot.item as Item;
            return card ? card.y + card.height + 8 : fallback;
        }

        function fromBottom(slot: Loader): real {
            return area.height - ((slot.item as Item)?.height ?? 0) - 10;
        }

        function above(slot: Loader, floor: real): real {
            const base = quoteSlot.item ? floor : area.height - 2;
            return base - ((slot.item as Item)?.height ?? 0) - 8;
        }

        component Slot: Loader {
            id: slot

            required property string widget
            property real cardX
            property real cardY
            property real cardWidth: 340
            property Component body
            property real fillBottom: -1

            z: (item as Item)?.z ?? 0
            active: root.primary && Store.ready && Store.enabled(widget)
            sourceComponent: Card {
                id: card

                cardId: slot.widget
                title: Store.catalog.find(w => w.id === slot.widget).title
                icon: Store.catalog.find(w => w.id === slot.widget).icon
                backdrop: root.backdrop
                bounds: area
                uiScale: root.uiScale
                defaultX: slot.cardX
                defaultY: slot.cardY
                width: slot.cardWidth
                fillBottom: slot.fillBottom

                Loader {
                    width: parent.width
                    sourceComponent: slot.body
                    onLoaded: {
                        if (item && item.room !== undefined)
                            item.room = Qt.binding(() => card.room);
                    }
                }
            }
        }

        // Расстановка по схеме хозяина: слева колонка «часы, сессия, железо», под ними
        // напоминалки; справа снизу цитаты, над ними песочница и пупырка. Погода — справа сверху.
        Slot {
            id: clockSlot

            widget: "clock"
            cardX: 16
            cardY: 12
            body: Component {
                ClockWidget {}
            }
        }
        Slot {
            id: sessionSlot

            widget: "session"
            cardX: 16
            cardY: area.below(clockSlot, 12)
            body: Component {
                SessionWidget {}
            }
        }
        Slot {
            id: statsSlot

            widget: "stats"
            cardX: 16
            cardY: area.below(sessionSlot, area.below(clockSlot, 12))
            body: Component {
                StatsWidget {}
            }
        }
        Slot {
            id: notesSlot

            widget: "notes"
            cardX: 16
            cardY: area.below(statsSlot, area.below(sessionSlot, area.below(clockSlot, 12)))
            fillBottom: 10
            body: Component {
                NotesWidget {}
            }
        }
        // правая колонка: погода сверху, песочница тянется между ней и цитатами, цитаты внизу
        Slot {
            id: quoteSlot

            widget: "quote"
            cardX: area.width - 356
            cardY: sandSlot.item ? area.fromBottom(quoteSlot) : area.below(weatherSlot, 12)
            cardWidth: 340
            body: Component {
                QuoteWidget {}
            }
        }
        Slot {
            id: sandSlot

            widget: "sand"
            cardX: area.width - 356
            cardY: area.below(weatherSlot, 12)
            fillBottom: quoteSlot.item ? area.height - (quoteSlot.item as Item).y + 8 : 10
            body: Component {
                SandWidget {
                    running: !root.covered && !GameMode.enabled
                }
            }
        }
        Slot {
            id: focusSlot

            widget: "focus"
            cardX: area.width - 712
            cardY: 12
            cardWidth: 340
            body: Component {
                PomodoroWidget {}
            }
        }
        Slot {
            id: popSlot

            widget: "pop"
            cardX: area.width - 712
            cardY: area.below(focusSlot, 12)
            body: Component {
                PopWidget {}
            }
        }
        Slot {
            id: weatherSlot

            widget: "weather"
            cardX: area.width - 356
            cardY: 12
            body: Component {
                WeatherWidget {}
            }
        }

        WidgetMenu {
            id: menu

            z: 50
        }
    }
}

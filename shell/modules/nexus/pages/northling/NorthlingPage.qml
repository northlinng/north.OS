// Страница «Northling» в настройках: скины, стекло, анимации, карточки стола, быстрые ссылки.
// Всё пишет `northling-skin` и Store, страница только нажимает кнопки.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.modules.northling
import qs.modules.northling.widgets

PageBase {
    id: root

    readonly property string skinBin: `${NorthConfig.bin}/northling-skin`
    readonly property list<string> motions: ["auto", "soft", "bouncy", "jelly"]
    readonly property var motionNames: ({
            auto: "Как в скине",
            soft: "Мягкие",
            bouncy: "Пружинистые",
            jelly: "Желе"
        })

    function run(...args): void {
        Quickshell.execDetached([skinBin, ...args]);
    }
    function shell(...args): void {
        Quickshell.execDetached(["caelestia", "shell", ...args]);
    }

    title: "north.OS"

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: "Скин"
        }

        Repeater {
            model: NorthConfig.available

            RowButton {
                id: row

                required property var modelData
                required property int index
                readonly property bool on: NorthConfig.skin === modelData.id

                first: index === 0
                last: index === NorthConfig.available.length - 1
                icon: modelData.icon
                text: modelData.title + (on ? "  ·  сейчас" : "")
                subtext: modelData.tagline
                trailingIcon: on ? "check_circle" : ""
                onClicked: NorthConfig.setSkin(modelData.id)
            }
        }

        SectionHeader {
            text: "Вид"
        }

        ToggleRow {
            first: true
            visible: NorthConfig.hasVariants
            text: "Светлая тема"
            subtext: "Светлый вариант текущего скина"
            checked: !NorthConfig.dark
            onToggled: root.run("mode", checked ? "light" : "dark")
        }
        ToggleRow {
            first: !NorthConfig.hasVariants
            text: "Стекло"
            subtext: "Полупрозрачные панели с размытием"
            checked: NorthConfig.glass
            onToggled: root.run("glass", checked ? "on" : "off")
        }
        ToggleRow {
            text: "Живые обои"
            subtext: "Пузырьки, звёзды и волны на рабочем столе"
            checked: NorthConfig.live
            onToggled: root.run("live", checked ? "on" : "off")
        }
        ToggleRow {
            text: "Милые фразы"
            subtext: ":3, UwU, nya~ в приветствиях и подсказках"
            checked: NorthConfig.phrases
            onToggled: root.run("phrases", checked ? "on" : "off")
        }
        SelectRow {
            id: motionRow

            last: true
            label: "Анимации"
            subtext: "Как двигаются окна и панели"
            menuItems: root.motions.map(m => motionItem.createObject(motionRow, {
                    text: root.motionNames[m],
                    key: m
                }))
            active: menuItems.find(i => i.key === NorthConfig.motion) ?? menuItems[0]
            onSelected: item => root.run("motion", item.key)

            Component {
                id: motionItem

                MenuItem {
                    property string key
                }
            }
        }

        SectionHeader {
            text: "Карточки на рабочем столе"
        }

        ToggleRow {
            first: true
            text: "Свободная расстановка"
            subtext: "Выключено: карточки сами встают ровной сеткой. Включено: тащи куда хочешь"
            checked: Store.layout === "free"
            onToggled: Store.setLayout(checked ? "free" : "grid")
        }

        Repeater {
            model: Store.catalog

            ToggleRow {
                required property var modelData
                required property int index

                text: modelData.title
                checked: Store.enabled(modelData.id)
                onToggled: Store.setEnabled(modelData.id, checked)
            }
        }
        RowButton {
            last: true
            icon: "restart_alt"
            text: "Расставить заново"
            subtext: "Вернуть карточки на свои места"
            visible: Store.layout === "free"
            onClicked: Store.resetPositions()
        }

        SectionHeader {
            text: "Погода"
        }

        TextFieldRow {
            first: true
            last: true
            label: "Город"
            subtext: "Например: Vilnius или 54.69,25.28"
            placeholderText: "Vilnius"
            value: GlobalConfig.services.weatherLocation
            onValueEdited: v => {
                GlobalConfig.services.weatherLocation = v.trim();
                Weather.reload();
            }
        }

        SectionHeader {
            text: "Быстрые окна"
        }

        RowButton {
            first: true
            icon: "wallpaper"
            text: "Выбор обоев"
            subtext: "Super + W"
            onClicked: root.shell("wallpapers", "toggle")
        }
        RowButton {
            icon: "music_note"
            text: "Большой плеер"
            subtext: "Super + B"
            onClicked: root.shell("player", "toggle")
        }
        RowButton {
            icon: "grid_view"
            text: "Обзор столов"
            subtext: "Super + Tab"
            onClicked: root.shell("overview", "toggle")
        }
        RowButton {
            last: true
            icon: "keyboard"
            text: "Горячие клавиши"
            subtext: "Super + /"
            onClicked: root.shell("cheatsheet", "toggle")
        }
    }
}

// Выбор обоев: плитки с превью на весь экран. Super+W или `caelestia shell wallpapers toggle`.
// Берёт всё из папки обоев (~/Pictures/Wallpapers, с подпапками). Идея из end-4/dots-hyprland, код свой.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.modules.northling
import qs.components.controls
import qs.services

Scope {
    id: root

    property bool shown: false
    property string category: ""

    readonly property var all: Wallpapers.list.filter(w => w.isImage)
    readonly property var categories: {
        const set = new Set();
        for (const w of all)
            set.add(Wallpapers.getCategoryFor(w) || "");
        return [...set].sort();
    }
    readonly property var visibleList: all.filter(w => category === "" || Wallpapers.getCategoryFor(w) === category).sort((a, b) => a.name.localeCompare(b.name))

    function label(c: string): string {
        return c === "" ? "Все" : c;
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        target: "wallpapers"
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
            WlrLayershell.namespace: "northling-wallpapers"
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

                anchors.centerIn: parent
                width: Math.min(win.width - 100, 1320)
                height: Math.min(win.height - 120, 800)
                radius: 30
                color: Qt.alpha(Colours.palette.m3surface, 0.9)
                border.width: 1
                border.color: Qt.alpha(Colours.palette.m3onSurface, 0.12)
                scale: win.visible ? 1 : 0.94
                opacity: win.visible ? 1 : 0
                focus: win.visible
                Keys.onEscapePressed: root.shown = false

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

                MouseArea {
                    anchors.fill: parent // не пускаем клики сквозь карточку
                }

                // шапка
                Item {
                    id: head

                    x: 28
                    y: 22
                    width: parent.width - 56
                    height: 44

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Обои"
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.title.builders.large.weight(Font.Black).build()
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 8

                        Repeater {
                            model: root.categories.length > 1 ? ["", ...root.categories.filter(c => c !== "")] : []

                            Rectangle {
                                id: chip

                                required property string modelData
                                readonly property bool on: root.category === modelData

                                width: chipText.implicitWidth + 28
                                height: 34
                                radius: 17
                                color: on ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.1)

                                StyledText {
                                    id: chipText

                                    anchors.centerIn: parent
                                    text: root.label(chip.modelData)
                                    color: chip.on ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                    font.weight: Font.Bold
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.category = chip.modelData
                                }
                            }
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: rnd.implicitWidth + 44
                        height: 38
                        radius: 19
                        color: Qt.alpha(Colours.palette.m3tertiary, 0.9)

                        Row {
                            anchors.centerIn: parent
                            spacing: 6

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "casino"
                                color: Colours.palette.m3onTertiary
                            }
                            StyledText {
                                id: rnd

                                anchors.verticalCenter: parent.verticalCenter
                                text: "Случайные"
                                color: Colours.palette.m3onTertiary
                                font.weight: Font.Bold
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Wallpapers.setRandom();
                                root.shown = false;
                            }
                        }
                    }
                }

                GridView {
                    id: grid

                    readonly property int cols: Math.max(2, Math.floor(width / 270))

                    x: 28
                    y: head.y + head.height + 18
                    width: parent.width - 56
                    height: parent.height - y - 46
                    clip: true
                    cellWidth: Math.floor(width / cols)
                    cellHeight: Math.round(cellWidth * 0.62)
                    model: ScriptModel {
                        values: root.visibleList
                    }
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Item {
                        id: cell

                        required property var modelData
                        required property int index
                        readonly property bool current: Wallpapers.actualCurrent === modelData.path

                        width: grid.cellWidth
                        height: grid.cellHeight

                        Stagger {
                            id: pop

                            when: win.visible
                            index: (cell.index % grid.cols) + Math.floor(cell.index / grid.cols)
                            step: 45
                            overshoot: 1.2
                        }

                        opacity: pop.value
                        scale: 0.88 + 0.12 * pop.value

                        Rectangle {
                            id: frame

                            anchors.fill: parent
                            anchors.margins: 7
                            radius: 18
                            color: Colours.palette.m3surfaceContainerHigh
                            border.width: cell.current ? 3 : 0
                            border.color: Colours.palette.m3primary
                            scale: area.containsMouse ? 1.035 : 1

                            Behavior on scale {
                                SpringAnimation {
                                    spring: 5
                                    damping: 0.4
                                }
                            }

                            Image {
                                id: pic

                                anchors.fill: parent
                                anchors.margins: cell.current ? 3 : 0
                                source: `file://${cell.modelData.path}`
                                sourceSize.width: 420
                                sourceSize.height: 260
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                layer.enabled: true
                                layer.effect: MultiEffect {
                                    maskEnabled: true
                                    maskSource: mask
                                }
                            }
                            Item {
                                id: mask

                                anchors.fill: pic
                                visible: false
                                layer.enabled: true

                                Rectangle {
                                    anchors.fill: parent
                                    radius: frame.radius - (cell.current ? 3 : 0)
                                }
                            }
                            // подпись при наведении
                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: 8
                                height: 28
                                radius: 14
                                color: Qt.alpha(Colours.palette.m3surface, 0.88)
                                opacity: area.containsMouse ? 1 : 0

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 120
                                    }
                                }

                                StyledText {
                                    anchors.centerIn: parent
                                    width: parent.width - 20
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    text: cell.modelData.baseName
                                    font.pixelSize: 13
                                }
                            }
                            Rectangle {
                                visible: cell.current
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 10
                                width: 30
                                height: 30
                                radius: 15
                                color: Colours.palette.m3primary

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    text: "check"
                                    color: Colours.palette.m3onPrimary
                                }
                            }
                            MouseArea {
                                id: area

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Wallpapers.setWallpaper(cell.modelData.path);
                                    root.shown = false;
                                }
                            }
                        }
                    }

                    StyledScrollBar.vertical: StyledScrollBar {
                        flickable: grid
                    }
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 16
                    color: Colours.palette.m3outline
                    text: root.visibleList.length === 0 ? "Пусто: положи картинки в ~/Pictures/Wallpapers" : `${root.visibleList.length} шт. · живые анимации играют на обоях скина · Esc — закрыть`
                }
            }
        }
    }
}

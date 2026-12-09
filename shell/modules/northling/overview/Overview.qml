// Обзор столов (Super+Tab): все столы сеткой с живыми окнами. Окна тащатся на другой стол,
// клик — перейти, средняя кнопка — закрыть, цифры 1…9 — прыжок на стол, Esc — выход.
// Задумка из end-4/dots-hyprland (GPL-3.0), код свой.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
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

    function cmd(lua: string, plain: string): void {
        Hypr.dispatch(Hypr.usingLua ? lua : plain);
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        target: "overview"
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData

            readonly property var monitor: Hypr.monitorFor(modelData)
            readonly property int shownCount: Math.max(1, Config.bar.workspaces.shown)
            readonly property int columns: shownCount > 4 ? 3 : Math.min(shownCount, 2)
            readonly property int rows: Math.ceil(shownCount / columns)
            readonly property int active: monitor?.activeWorkspace?.id ?? 1
            readonly property int first: Math.floor((Math.max(1, active) - 1) / shownCount) * shownCount + 1
            readonly property real gap: 14
            // ячейка повторяет пропорции экрана, поэтому окна ложатся один в один
            readonly property real cellW: Math.min((width * 0.86 - gap * (columns - 1)) / columns, (height * 0.74 - gap * (rows - 1)) / rows * (width / height))
            readonly property real cellH: cellW * height / width
            readonly property real k: cellW / width
            property int dragFrom: -1
            property int dragTo: -1

            screen: modelData
            visible: root.shown
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.namespace: "northling-overview"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Colours.palette.m3scrim, 0.55)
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
                    if (e.key === Qt.Key_Tab && (e.modifiers & Qt.MetaModifier))
                        root.shown = false;
                    else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) {
                        const n = win.first + (e.key - Qt.Key_1);
                        if (n < win.first + win.shownCount) {
                            Hypr.focusWorkspace(n);
                            root.shown = false;
                        }
                    }
                }

                Item {
                    id: board

                    anchors.centerIn: parent
                    width: win.cellW * win.columns + win.gap * (win.columns - 1)
                    height: win.cellH * win.rows + win.gap * (win.rows - 1)
                    scale: win.visible ? 1 : 0.92
                    opacity: win.visible ? 1 : 0

                    Behavior on scale {
                        NumberAnimation {
                            duration: 260
                            easing.type: Easing.OutBack
                            easing.overshoot: 0.6
                        }
                    }
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 180
                        }
                    }

                    // сами столы
                    Repeater {
                        model: win.shownCount

                        Rectangle {
                            id: space

                            required property int index
                            readonly property int ws: win.first + index
                            readonly property bool current: win.active === ws
                            property bool over: false

                            Stagger {
                                id: pop

                                when: win.visible
                                index: space.index
                                step: 55
                                overshoot: 1.1
                            }

                            opacity: pop.value
                            scale: (0.8 + 0.2 * pop.value) * (over ? 1.02 : 1)

                            Behavior on scale {
                                SpringAnimation {
                                    spring: 6
                                    damping: 0.4
                                }
                            }

                            x: (index % win.columns) * (win.cellW + win.gap)
                            y: Math.floor(index / win.columns) * (win.cellH + win.gap)
                            width: win.cellW
                            height: win.cellH
                            radius: 22
                            color: Qt.alpha(Colours.palette.m3surface, over ? 0.78 : 0.6)
                            border.width: current || over ? 2 : 1
                            border.color: current ? Colours.palette.m3primary : over ? Colours.palette.m3tertiary : Qt.alpha(Colours.palette.m3onSurface, 0.12)

                            Behavior on color {
                                CAnim {}
                            }

                            StyledText {
                                anchors.centerIn: parent
                                text: space.ws
                                color: Qt.alpha(Colours.palette.m3onSurface, 0.12)
                                font.family: Tokens.font.body.medium.family
                                font.pixelSize: space.height * 0.5
                                font.weight: Font.Black
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    Hypr.focusWorkspace(space.ws);
                                    root.shown = false;
                                }
                            }
                            DropArea {
                                anchors.fill: parent
                                onEntered: {
                                    win.dragTo = space.ws;
                                    space.over = win.dragFrom !== space.ws;
                                }
                                onExited: {
                                    space.over = false;
                                    if (win.dragTo === space.ws)
                                        win.dragTo = -1;
                                }
                            }
                        }
                    }

                    // окна
                    Repeater {
                        model: ScriptModel {
                            values: Hypr.toplevels.values.filter(t => {
                                const o = t.lastIpcObject;
                                return o?.mapped && o.workspace?.id >= win.first && o.workspace.id < win.first + win.shownCount && o.monitor === win.monitor?.id;
                            })
                        }

                        Item {
                            id: tile

                            required property var modelData
                            readonly property var o: modelData.lastIpcObject
                            readonly property string address: `0x${modelData.address}`
                            readonly property int idx: o.workspace.id - win.first
                            readonly property real homeX: (idx % win.columns) * (win.cellW + win.gap) + Math.max(0, (o.at[0] - (win.monitor?.lastIpcObject?.x ?? 0)) * win.k)
                            readonly property real homeY: Math.floor(idx / win.columns) * (win.cellH + win.gap) + Math.max(0, (o.at[1] - (win.monitor?.lastIpcObject?.y ?? 0)) * win.k)

                            function settle(): void {
                                x = Qt.binding(() => tile.homeX);
                                y = Qt.binding(() => tile.homeY);
                            }

                            x: homeX
                            y: homeY
                            width: Math.max(24, o.size[0] * win.k)
                            height: Math.max(24, o.size[1] * win.k)
                            z: grab.drag.active ? 99 : 1
                            scale: (0.7 + 0.3 * appear.value) * (grab.drag.active ? 1.07 : grab.containsMouse ? 1.03 : 1)
                            opacity: grab.drag.active ? 0.85 : appear.value
                            rotation: grab.drag.active ? 2.5 : 0

                            Behavior on rotation {
                                SpringAnimation {
                                    spring: 5
                                    damping: 0.3
                                }
                            }
                            Stagger {
                                id: appear

                                when: win.visible
                                index: 6 + tile.idx * 2 + (tile.x > 0 ? 1 : 0)
                                step: 40
                                overshoot: 1.6
                            }

                            Behavior on x {
                                enabled: !grab.drag.active
                                NumberAnimation {
                                    duration: 260
                                    easing.type: Easing.OutCubic
                                }
                            }
                            Behavior on y {
                                enabled: !grab.drag.active
                                NumberAnimation {
                                    duration: 260
                                    easing.type: Easing.OutCubic
                                }
                            }
                            Behavior on scale {
                                SpringAnimation {
                                    spring: 5
                                    damping: 0.4
                                }
                            }

                            Drag.active: grab.drag.active
                            Drag.hotSpot.x: width / 2
                            Drag.hotSpot.y: height / 2

                            Rectangle {
                                id: clip

                                anchors.fill: parent
                                radius: 12
                                color: Qt.alpha(Colours.palette.m3surfaceContainerHigh, 0.9)
                                clip: true
                                layer.enabled: true

                                ScreencopyView {
                                    anchors.fill: parent
                                    captureSource: win.visible ? tile.modelData.wayland : null
                                    live: true
                                }
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: 12
                                color: grab.containsMouse ? Qt.alpha(Colours.palette.m3primary, 0.12) : "transparent"
                                border.width: grab.containsMouse ? 2 : 1
                                border.color: grab.containsMouse ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.2)
                            }
                            // подпись в уголке
                            Rectangle {
                                visible: tile.width > 90 && grab.containsMouse
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                                anchors.margins: 6
                                height: 22
                                width: Math.min(parent.width - 12, cap.implicitWidth + 16)
                                radius: 11
                                color: Qt.alpha(Colours.palette.m3surface, 0.85)

                                StyledText {
                                    id: cap

                                    anchors.centerIn: parent
                                    width: parent.width - 12
                                    text: tile.o.title || tile.o.class
                                    elide: Text.ElideRight
                                    font.pixelSize: 12
                                }
                            }

                            MouseArea {
                                id: grab

                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                                drag.target: tile
                                cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                onPressed: win.dragFrom = tile.o.workspace.id
                                onReleased: e => {
                                    const to = win.dragTo;
                                    win.dragFrom = -1;
                                    win.dragTo = -1;
                                    if (e.button === Qt.LeftButton && drag.active && to !== -1 && to !== tile.o.workspace.id)
                                        root.cmd(`hl.dsp.window.move({ workspace = "${to}", follow = false, window = "address:${tile.address}" })`, `movetoworkspacesilent ${to},address:${tile.address}`);
                                    tile.settle();
                                }
                                onClicked: e => {
                                    if (e.button === Qt.MiddleButton) {
                                        root.cmd(`hl.dsp.window.close({ window = "address:${tile.address}" })`, `closewindow address:${tile.address}`);
                                        return;
                                    }
                                    root.cmd(`hl.dsp.focus({ window = "address:${tile.address}" })`, `focuswindow address:${tile.address}`);
                                    root.shown = false;
                                }
                            }
                        }
                    }
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: board.bottom
                    anchors.topMargin: 18
                    text: "Тащи окна на другие столы · клик — перейти · средняя кнопка — закрыть · Esc — выйти"
                    color: Colours.palette.m3onSurfaceVariant
                }
            }
        }
    }
}

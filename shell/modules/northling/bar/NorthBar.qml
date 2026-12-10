// Нижняя панель группами-пилюлями (раскладка по мотивам end-4/dots-hyprland):
// меню, приложения и окно слева; железо с музыкой, столы и часы с кнопками в центре; трей и статус справа.
// Всплывашки (звук, сеть, меню трея) — штатные из оболочки, открываются наведением.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import Caelestia.Config
import qs.components
import qs.components.effects
import qs.services
import qs.utils
import qs.modules.bar.components
import qs.modules.bar.components.status
import qs.modules.bar.popouts as BarPopouts
import qs.modules.northling

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts

    // на узких мониторах прячем второстепенное
    readonly property bool roomy: width >= 1700
    readonly property bool medium: width >= 1400

    readonly property var statusIds: Config.bar.statusIcons.values.filter(e => e.enabled).map(e => e.id)

    function closeTray(): void {
    }

    // какая всплывашка под курсором; x — в координатах панели (= окна)
    function checkPopout(x: real): void {
        for (const holder of [tray, status]) {
            const local = root.mapToItem(holder, x, 0).x;
            const item = holder.childAt(local, holder.height / 2) as Slot;
            if (item && item.popout && (holder === tray ? Config.bar.popouts.tray : Config.bar.popouts.statusIcons)) {
                popouts.currentName = item.popout;
                popouts.currentCenter = Qt.binding(() => item.mapToItem(root, item.width / 2, 0).x);
                popouts.hasCurrent = true;
                return;
            }
        }
        popouts.hasCurrent = false;
    }

    // колесо: над столами — переключать, справа — громкость, слева — яркость
    function handleWheel(x: real, angleDelta: point): void {
        const up = angleDelta.y > 0;
        const ws = root.mapToItem(spaces, x, 0).x;
        if (ws >= 0 && ws <= spaces.width) {
            const id = Hypr.monitorFor(screen)?.activeWorkspace?.id ?? 1;
            if (!up || id > 1)
                Hypr.focusWorkspace(id + (up ? -1 : 1));
        } else if (x > width / 2) {
            if (up)
                Audio.incrementVolume();
            else
                Audio.decrementVolume();
        } else {
            const monitor = Brightness.getMonitorForScreen(screen);
            monitor?.setBrightness(monitor.brightness + (up ? 1 : -1) * GlobalConfig.services.brightnessIncrement);
        }
    }

    component Slot: Item {
        property string popout

        width: 32
        height: 34
    }

    component ToolButton: Rectangle {
        id: tool

        property alias icon: glyph.text
        property bool active: false

        signal clicked

        width: 28
        height: 28
        radius: 14
        color: active ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.07)

        StateLayer {
            radius: parent.radius
            onClicked: tool.clicked()
        }
        MaterialIcon {
            id: glyph

            anchors.centerIn: parent
            color: tool.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            fill: tool.active ? 1 : 0
        }
    }

    component RoundButton: Rectangle {
        id: button

        property alias icon: symbol.text
        property color tint: Colours.palette.m3onSurface

        signal clicked

        width: 40
        height: 40
        radius: width / 2
        color: "transparent"

        StateLayer {
            radius: parent.radius
            onClicked: button.clicked()
        }

        MaterialIcon {
            id: symbol

            anchors.centerIn: parent
            color: button.tint
            fontStyle: Tokens.font.icon.medium
        }
    }

    Row {
        id: left

        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        // «n.» — лавандовая плитка с прозрачной вырезанной буквой
        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            scale: start.pressed ? 0.9 : start.containsMouse || root.screenState.launcher ? 1.08 : 1

            Behavior on scale {
                SpringAnimation {
                    spring: 5
                    damping: 0.25
                }
            }

            Rectangle {
                id: tile

                anchors.fill: parent
                radius: 14
                color: "#b9a7ff"
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskInverted: true
                    maskSource: letter
                    maskThresholdMin: 0.4
                    maskSpreadAtMin: 0.6
                }
            }
            Item {
                id: letter

                anchors.fill: parent
                visible: false
                layer.enabled: true

                TextMetrics {
                    id: nm

                    text: "n."
                    font: nText.font
                }
                Text {
                    id: nText

                    x: (parent.width - nm.tightBoundingRect.width) / 2 - (nm.tightBoundingRect.x - nm.boundingRect.x)
                    y: (parent.height - nm.tightBoundingRect.height) / 2 - (nm.tightBoundingRect.y - nm.boundingRect.y)
                    text: "n."
                    font.family: Tokens.font.body.medium.family
                    font.pixelSize: 24
                    font.weight: Font.Black
                    color: "black"
                }
            }
            MouseArea {
                id: start

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.screenState.launcher = !root.screenState.launcher
            }
        }
    }

    Row {
        id: center

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Group {
            order: 1
            Resources {}
            Media {
                visible: root.roomy
            }
        }

        Workspaces {
            order: 2
            id: spaces

            screen: root.screen
        }

        Group {
            order: 3
            pad: 8
            spacing: 6

            // часы: клик открывает дашборд (календарь, погода, плеер)
            Item {
                width: clock.implicitWidth + 12
                height: parent.height

                StyledText {
                    id: clock

                    anchors.centerIn: parent
                    text: `${Time.format("hh:mm")}${root.medium ? " • " + Time.date.toLocaleDateString(Qt.locale(), "ddd, d MMM") : ""}`
                    font: Tokens.font.body.builders.small.weight(Font.Bold).build()
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.screenState.dashboard = !root.screenState.dashboard
                }
            }

            Row {
                visible: root.medium
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                ToolButton {
                    icon: "screenshot_region"
                    onClicked: Quickshell.execDetached([`${NorthConfig.bin}/northling-screenshot`, "area"])
                }
                ToolButton {
                    icon: "palette"
                    onClicked: Quickshell.execDetached([`${NorthConfig.bin}/northling-skin`, "next"])
                }
                ToolButton {
                    icon: "coffee"
                    active: IdleInhibitor.enabled
                    onClicked: IdleInhibitor.enabled = !IdleInhibitor.enabled
                }
                ToolButton {
                    icon: "sports_esports"
                    active: GameMode.enabled
                    onClicked: GameMode.enabled = !GameMode.enabled
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Row {
            id: tray

            anchors.verticalCenter: parent.verticalCenter

            Repeater {
                // порядок тот же, что у всплывашек трея в оболочке
                model: ScriptModel {
                    values: SystemTray.items.values.filter(i => i.status !== Status.Passive && !GlobalConfig.bar.tray.hiddenIcons.includes(i.id))
                }

                Slot {
                    id: entry

                    required property SystemTrayItem modelData
                    required property int index

                    popout: modelData.hasMenu ? `traymenu${index}` : ""

                    TrayItem {
                        anchors.centerIn: parent
                        modelData: entry.modelData
                    }
                }
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: status.width + 14
            height: 40
            radius: 14
            color: Colours.tPalette.m3surfaceContainer

            // клик по статусу — быстрые переключатели
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.screenState.utilities = !root.screenState.utilities
            }

            Row {
                id: status

                anchors.centerIn: parent

                Slot {
                    popout: "lockstatus"
                    visible: root.statusIds.includes("lockStatus") && (Hypr.capsLock || Hypr.numLock)

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: Hypr.capsLock ? "keyboard_capslock_badge" : "looks_one"
                        color: Colours.palette.m3tertiary
                    }
                }
                Slot {
                    popout: "kblayout"
                    visible: root.statusIds.includes("kbLayout")

                    StyledText {
                        anchors.centerIn: parent
                        text: Hypr.kbLayout.toUpperCase()
                        color: Colours.palette.m3secondary
                        font: Tokens.font.label.builders.large.weight(Font.Bold).build()
                    }
                }
                Slot {
                    popout: "audio"
                    visible: root.statusIds.includes("audio")

                    MaterialIcon {
                        anchors.centerIn: parent
                        animate: true
                        text: Icons.getVolumeIcon(Audio.volume, Audio.muted)
                        color: Colours.palette.m3secondary
                        fill: 1
                    }
                }
                Slot {
                    popout: "network"
                    visible: root.statusIds.includes("network")

                    MaterialIcon {
                        anchors.centerIn: parent
                        animate: true
                        text: Nmcli.activeEthernet ? "cable" : Nmcli.active ? Icons.getNetworkIcon(Nmcli.active.strength ?? 0) : "wifi_off"
                        color: Colours.palette.m3secondary
                    }
                }
                Slot {
                    popout: "bluetooth"
                    visible: root.statusIds.includes("bluetooth")

                    MaterialIcon {
                        anchors.centerIn: parent
                        animate: true
                        text: !Bluetooth.defaultAdapter?.enabled ? "bluetooth_disabled" : Bluetooth.devices.values.some(d => d.connected) ? "bluetooth_connected" : "bluetooth" // qmllint disable unresolved-type
                        color: Colours.palette.m3secondary
                    }
                }
                Slot {
                    popout: "battery"
                    visible: root.statusIds.includes("battery")

                    BatteryStatus {
                        anchors.centerIn: parent
                        colour: Colours.palette.m3secondary
                    }
                }
            }
        }

        RoundButton {
            anchors.verticalCenter: parent.verticalCenter
            icon: Notifs.list.length > 0 ? "notifications_unread" : "notifications"
            tint: Notifs.list.length > 0 ? Colours.palette.m3tertiary : Colours.palette.m3onSurfaceVariant
            onClicked: root.screenState.sidebar = !root.screenState.sidebar
        }

        RoundButton {
            anchors.verticalCenter: parent.verticalCenter
            icon: "power_settings_new"
            tint: Colours.palette.m3error
            onClicked: root.screenState.session = !root.screenState.session
        }
    }
}

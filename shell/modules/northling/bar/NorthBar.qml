// Нижняя панель: меню и рабочие столы слева, приложения в центре, трей, статус и часы справа.
// Всплывашки (звук, сеть, меню трея) — штатные из оболочки, открываются наведением.
pragma ComponentBehavior: Bound

import QtQuick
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
        if (x >= left.x && x <= left.x + left.width) {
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

    component RoundButton: Rectangle {
        id: button

        property alias icon: symbol.text
        property color tint: Colours.palette.m3onSurface

        signal clicked

        width: 38
        height: 38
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
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Rectangle {
            width: 40
            height: 40
            radius: 15
            color: root.screenState.launcher ? Colours.palette.m3primary : Colours.palette.m3primaryContainer
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color {
                CAnim {}
            }

            StateLayer {
                radius: parent.radius
                onClicked: root.screenState.launcher = !root.screenState.launcher
            }

            StyledText {
                anchors.centerIn: parent
                text: NorthConfig.phrases ? ":3" : "n"
                color: root.screenState.launcher ? Colours.palette.m3onPrimary : Colours.palette.m3onPrimaryContainer
                font: Tokens.font.title.builders.medium.weight(Font.Bold).build()
            }
        }

        Workspaces {
            anchors.verticalCenter: parent.verticalCenter
            screen: root.screen
        }
    }

    AppsRow {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        visible: NorthConfig.dockEnabled
        screenState: root.screenState
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 12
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
            height: 34
            radius: height / 2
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

        // часы: клик открывает дашборд (календарь, погода, плеер)
        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: clock.width + 18
            height: 42

            StateLayer {
                radius: Tokens.rounding.large
                onClicked: root.screenState.dashboard = !root.screenState.dashboard
            }

            Column {
                id: clock

                anchors.centerIn: parent

                StyledText {
                    anchors.right: parent.right
                    text: Time.format("hh:mm")
                    font: Tokens.font.body.builders.medium.weight(Font.Bold).build()
                }
                StyledText {
                    anchors.right: parent.right
                    text: Time.date.toLocaleDateString(Qt.locale(), "ddd, d MMM")
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.small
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

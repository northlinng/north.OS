// Рабочие столы: точки, активный растягивается в пилюлю.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

Rectangle {
    id: root

    required property ShellScreen screen

    readonly property int shown: Math.max(1, Config.bar.workspaces.shown)
    readonly property int active: Hypr.monitorFor(screen)?.activeWorkspace?.id ?? 1
    readonly property int first: Math.floor((Math.max(1, active) - 1) / shown) * shown + 1

    implicitWidth: row.width + 20
    implicitHeight: 34
    radius: height / 2
    color: Colours.tPalette.m3surfaceContainer

    Row {
        id: row

        anchors.centerIn: parent

        Repeater {
            model: root.shown

            MouseArea {
                id: item

                required property int index
                readonly property int ws: root.first + index
                readonly property bool current: root.active === ws
                readonly property bool occupied: Hypr.workspaces.values.some(w => w.id === ws && (w.lastIpcObject?.windows ?? 0) > 0)

                width: dot.width + 8
                height: 34
                cursorShape: Qt.PointingHandCursor
                onClicked: Hypr.focusWorkspace(ws)

                Rectangle {
                    id: dot

                    anchors.centerIn: parent
                    width: item.current ? 28 : 10
                    height: 10
                    radius: 5
                    color: item.current ? Colours.palette.m3primary : item.occupied ? Colours.palette.m3secondary : Colours.palette.m3outlineVariant

                    Behavior on width {
                        SpringAnimation {
                            spring: 5
                            damping: 0.32
                            epsilon: 0.1
                        }
                    }
                    Behavior on color {
                        CAnim {}
                    }
                }
            }
        }
    }
}

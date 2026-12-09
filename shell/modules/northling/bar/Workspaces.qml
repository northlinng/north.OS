// Рабочие столы со значками открытых приложений. Занятые соседи сливаются в одну полоску,
// метка активного тянется за переключением, как резинка.
// Задумка из end-4/dots-hyprland (GPL-3.0), код свой.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Caelestia.Config
import qs.components
import qs.services

Group {
    id: root

    required property ShellScreen screen

    readonly property int shown: Math.max(1, Config.bar.workspaces.shown)
    readonly property int active: Hypr.monitorFor(screen)?.activeWorkspace?.id ?? 1
    readonly property int first: Math.floor((Math.max(1, active) - 1) / shown) * shown + 1
    readonly property int cell: 30

    // приложение для значка: самое большое окно стола
    function biggest(ws: int): string {
        let best = "", area = -1;
        for (const t of Hypr.toplevels.values) {
            const o = t.lastIpcObject;
            if (t.workspace?.id !== ws || !o?.class)
                continue;
            const size = (o.size?.[0] ?? 0) * (o.size?.[1] ?? 0);
            if (size > area) {
                area = size;
                best = o.class;
            }
        }
        return best;
    }

    pad: 5
    spacing: 0

    Item {
        width: root.shown * root.cell
        height: root.height

        Repeater {
            model: root.shown

            Rectangle {
                required property int index
                readonly property bool used: root.biggest(root.first + index) !== ""
                readonly property bool joinLeft: used && index > 0 && root.biggest(root.first + index - 1) !== ""
                readonly property bool joinRight: used && index < root.shown - 1 && root.biggest(root.first + index + 1) !== ""

                x: index * root.cell + (joinLeft ? -root.cell / 2 : 0)
                y: (root.height - root.cell) / 2
                width: used ? root.cell + (joinLeft ? root.cell / 2 : 0) + (joinRight ? root.cell / 2 : 0) : 0
                height: root.cell
                radius: height / 2
                color: Colours.palette.m3secondaryContainer
                opacity: 0.55
            }
        }

        Rectangle {
            id: marker

            readonly property int target: root.active - root.first
            property real fast: target
            property real slow: target

            x: Math.min(fast, slow) * root.cell + 2
            y: (root.height - height) / 2
            width: Math.abs(fast - slow) * root.cell + root.cell - 4
            height: root.cell - 4
            radius: height / 2
            color: Colours.palette.m3primary

            Behavior on fast {
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on slow {
                NumberAnimation {
                    duration: 380
                    easing.type: Easing.OutCubic
                }
            }
        }

        Repeater {
            model: root.shown

            MouseArea {
                id: item

                required property int index
                readonly property int ws: root.first + index
                readonly property bool current: root.active === ws
                readonly property string app: root.biggest(ws)

                x: index * root.cell
                width: root.cell
                height: root.height
                cursorShape: Qt.PointingHandCursor
                onClicked: Hypr.focusWorkspace(ws)

                IconImage {
                    anchors.centerIn: parent
                    visible: item.app !== ""
                    implicitSize: item.current ? 20 : 18
                    source: item.app ? Quickshell.iconPath(DesktopEntries.heuristicLookup(item.app)?.icon ?? item.app, "application-x-executable") : ""
                }
                Rectangle {
                    anchors.centerIn: parent
                    visible: item.app === ""
                    width: item.current ? 8 : 6
                    height: width
                    radius: width / 2
                    color: item.current ? Colours.palette.m3onPrimary : Colours.palette.m3outline
                }
            }
        }
    }
}

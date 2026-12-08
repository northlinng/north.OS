// Сама полоса дока (отдельно от окна, чтобы её можно было проверить и переиспользовать).
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.northling
import qs.modules.launcher.services

Item {
    id: root

    property ScreenState screenState

    readonly property int iconSize: 46
    readonly property int step: iconSize + 12
    property real pointer: -1000

    // запущенные окна по приложениям: id ярлыка (или класс окна) → список окон
    readonly property var running: {
        const map = {};
        for (const t of ToplevelManager.toplevels.values) {
            if (!t.appId)
                continue;
            const key = DesktopEntries.heuristicLookup(t.appId)?.id ?? t.appId;
            (map[key] = map[key] ?? []).push(t);
        }
        return map;
    }

    readonly property var apps: {
        DesktopEntries.applications.values; // пересчитать, когда ярлыки загрузятся
        const out = [], seen = {};
        for (const id of NorthConfig.pinned) {
            const entry = DesktopEntries.heuristicLookup(id);
            if (entry && !seen[entry.id]) {
                seen[entry.id] = true;
                out.push({
                    key: entry.id,
                    pinId: id,
                    entry
                });
            }
        }
        for (const key in running)
            if (!seen[key])
                out.push({
                    key,
                    pinId: "",
                    entry: DesktopEntries.heuristicLookup(key)
                });
        return out;
    }

    // увеличение значка в зависимости от расстояния до курсора
    function zoom(index: int): real {
        if (pointer < 0)
            return 1;
        const d = (pointer - (index * step + step / 2)) / (step * 1.15);
        return 1 + 0.42 * Math.exp(-d * d);
    }

    function togglePin(app: var): void {
        const ids = [...NorthConfig.pinned];
        if (app.pinId)
            ids.splice(ids.indexOf(app.pinId), 1);
        else
            ids.push(app.key);
        NorthConfig.setPinned(ids);
    }

    implicitWidth: row.width + 20
    implicitHeight: iconSize + 24
    width: implicitWidth
    height: implicitHeight

    Rectangle {
        anchors.fill: parent
        radius: Tokens.rounding.extraLarge
        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.9)
        border.width: 1
        border.color: Qt.alpha(Colours.palette.m3primary, 0.22)

        Behavior on color {
            CAnim {}
        }
    }

    HoverHandler {
        onPointChanged: root.pointer = hovered ? point.position.x - row.x : -1000
        onHoveredChanged: {
            if (!hovered)
                root.pointer = -1000;
        }
    }

    Row {
        id: row

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12

        Repeater {
            model: ScriptModel {
                values: root.apps
                objectProp: "key"
            }

            DockItem {
                id: item

                required property var modelData
                required property int index

                readonly property var windows: root.running[modelData.key] ?? []

                size: root.iconSize
                zoom: root.zoom(index)
                label: modelData.entry?.name ?? modelData.key
                dots: windows.length
                focused: windows.some(w => w.activated)

                onActivated: button => {
                    if (button === Qt.RightButton) {
                        root.togglePin(modelData);
                    } else if (button === Qt.LeftButton && windows.length > 0) {
                        const next = (windows.findIndex(w => w.activated) + 1) % windows.length;
                        windows[next].activate();
                    } else if (modelData.entry) {
                        item.bounce();
                        Apps.launch(modelData.entry);
                    }
                }

                IconImage {
                    anchors.fill: parent
                    asynchronous: true
                    source: {
                        const icon = item.modelData.entry?.icon ?? item.modelData.key;
                        return icon.startsWith("/") ? `file://${icon}` : Quickshell.iconPath(icon, "application-x-executable");
                    }
                }
            }
        }

        DockItem {
            size: root.iconSize
            zoom: root.zoom(root.apps.length)
            label: Phrases.say("Все приложения", "Все приложения :3")
            onActivated: {
                if (root.screenState)
                    root.screenState.launcher = true;
            }

            Rectangle {
                anchors.fill: parent
                radius: width * 0.32
                color: Colours.palette.m3primaryContainer

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "apps"
                    color: Colours.palette.m3onPrimaryContainer
                    fontStyle: Tokens.font.icon.large
                }
            }
        }
    }
}

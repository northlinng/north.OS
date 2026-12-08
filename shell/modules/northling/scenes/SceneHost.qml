// Живой фон: выбирает сцену скина, передаёт мышь, замирает под окнами и в играх.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.modules.northling

Item {
    id: root

    required property ShellScreen screen

    // свои обои из лаунчера выключают сцену: рисуется она только поверх обоев скина
    readonly property bool shown: NorthConfig.live && /\/northling-[a-z0-9_-]+\.(png|jpg|webp)$/.test(Wallpapers.current)
    readonly property bool covered: (Hypr.monitorFor(screen)?.activeWorkspace?.lastIpcObject?.windows ?? 0) > 0
    readonly property bool animate: shown && !(NorthConfig.pauseWhenCovered && covered) && !GameMode.enabled

    Loader {
        id: loader

        anchors.fill: parent
        active: root.shown
        source: {
            const scenes = {
                classic: "ClassicScene.qml",
                space: "SpaceScene.qml",
                sea: "SeaScene.qml",
                minimal: "MinimalScene.qml",
                art: "ArtScene.qml"
            };
            return scenes[NorthConfig.scene] ?? "MinimalScene.qml";
        }
        onLoaded: item.running = Qt.binding(() => root.animate)
    }

    MouseArea {
        readonly property Scene scene: loader.item as Scene

        anchors.fill: parent
        enabled: root.shown
        hoverEnabled: true

        onPositionChanged: e => {
            if (!scene)
                return;
            scene.mx = e.x;
            scene.my = e.y;
            scene.hovered = true;
            if (pressed)
                scene.drag(e.x, e.y);
        }
        onPressed: e => scene?.press(e.x, e.y)
        onReleased: scene?.release()
        onExited: {
            if (scene)
                scene.hovered = false;
        }
    }
}

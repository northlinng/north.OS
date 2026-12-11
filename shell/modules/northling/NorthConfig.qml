pragma Singleton

// Настройки Northling: ~/.config/northling/northling.json
// Файл пишут `northling skin` и панель (закрепление приложений).
import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    readonly property string path: `${Quickshell.env("XDG_CONFIG_HOME") || `${Paths.home}/.config`}/northling/northling.json`
    readonly property string bin: `${Paths.home}/.local/bin`

    property var data: ({})

    readonly property string skin: data.skin ?? "classic"
    readonly property string scene: data.active?.scene ?? "classic"
    readonly property var colors: data.active?.colors ?? ({})
    readonly property bool dark: (data.active?.mode ?? "dark") === "dark"
    readonly property bool hasVariants: data.active?.hasVariants ?? false
    readonly property var available: data.available ?? []
    readonly property bool live: data.live ?? true
    readonly property bool pauseWhenCovered: data.pauseWhenCovered ?? true
    readonly property bool phrases: data.phrases ?? true
    readonly property bool glass: data.glass ?? true
    readonly property string motion: data.motion ?? "auto"

    function color(name: string, fallback: color): color {
        return colors[name] ?? fallback;
    }

    function setSkin(id: string): void {
        Quickshell.execDetached([`${bin}/northling-skin`, id]);
    }

    Timer {
        interval: 600000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: Quickshell.execDetached([`${root.bin}/northling-skin`, "wall", "tick"])
    }

    FileView {
        id: file

        path: root.path
        watchChanges: true
        printErrors: false
        atomicWrites: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.data = JSON.parse(text());
            } catch (e) {
                console.warn("northling.json:", e);
            }
        }
    }
}

pragma Singleton

// Сколько длится сессия и в каком окне проведено больше всего времени.
// Считает активное окно; пока никто не трогает мышь и клавиатуру, не считает.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Singleton {
    id: root

    readonly property int step: 5
    property var apps: ({})
    property double started: Date.now()
    property double now: Date.now()
    property bool ready: false

    readonly property int elapsed: Math.max(0, Math.floor((now - started) / 1000))
    readonly property var top: Object.keys(apps).map(id => ({
                id: id,
                seconds: apps[id]
            })).sort((a, b) => b.seconds - a.seconds).slice(0, 4)

    function span(seconds: int): string {
        const h = Math.floor(seconds / 3600);
        const m = Math.floor(seconds % 3600 / 60);
        if (h > 0)
            return `${h} ч ${m} мин`;
        return m > 0 ? `${m} мин` : "меньше минуты";
    }

    function store(): void {
        file.setText(JSON.stringify({
            started: started,
            apps: apps
        }));
    }

    IdleMonitor {
        id: idle

        timeout: 180
    }

    // XDG_RUNTIME_DIR очищается при выходе, так что файл живёт ровно одну сессию
    FileView {
        id: file

        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/northling-usage.json`
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                const saved = JSON.parse(text());
                root.apps = saved.apps ?? {};
                root.started = Math.min(root.started, saved.started ?? root.started);
            } catch (e) {
                console.warn("northling-usage.json:", e);
            }
            root.ready = true;
        }
        onLoadFailed: root.ready = true
    }

    // настоящее начало сессии — запуск Hyprland, а не перезапуск оболочки
    Process {
        running: true
        command: ["ps", "-o", "etimes=", "-C", "Hyprland"]
        stdout: StdioCollector {
            onStreamFinished: {
                const seconds = parseInt(text.trim().split("\n")[0]);
                if (seconds > 0)
                    root.started = Date.now() - seconds * 1000;
            }
        }
    }

    Timer {
        property int ticks: 0

        interval: root.step * 1000
        running: root.ready
        repeat: true
        onTriggered: {
            root.now = Date.now();
            const id = ToplevelManager.activeToplevel?.appId ?? "";
            if (id && !idle.isIdle)
                root.apps = Object.assign({}, root.apps, {
                    [id]: (root.apps[id] ?? 0) + root.step
                });
            if (++ticks % 6 === 0)
                root.store();
        }
    }
}

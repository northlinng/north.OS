pragma Singleton

// Состояние виджетов: что включено, где лежит, напоминалки и счётчик пупырки.
// ~/.local/state/northling/widgets.json
import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    readonly property string dir: `${Quickshell.env("XDG_STATE_HOME") || `${Paths.home}/.local/state`}/northling`
    readonly property var catalog: [
        {
            id: "clock",
            title: "Часы",
            icon: "schedule",
            on: true
        },
        {
            id: "weather",
            title: "Погода",
            icon: "partly_cloudy_day",
            on: true
        },
        {
            id: "session",
            title: "Сессия",
            icon: "hourglass_top",
            on: true
        },
        {
            id: "stats",
            title: "Железо",
            icon: "monitor_heart",
            on: true
        },
        {
            id: "quote",
            title: "Цитаты",
            icon: "format_quote",
            on: true
        },
        {
            id: "sand",
            title: "Песочница",
            icon: "grain",
            on: true
        },
        {
            id: "notes",
            title: "Напоминалки",
            icon: "checklist",
            on: true
        },
        {
            id: "focus",
            title: "Помодоро",
            icon: "timer",
            on: false
        },
        {
            id: "pop",
            title: "Пупырка",
            icon: "bubble_chart",
            on: false
        }
    ]

    property var data: ({})
    property bool ready: false

    readonly property var notes: data.notes ?? []
    readonly property int popped: data.popped ?? 0

    function enabled(id: string): bool {
        return data.enabled?.[id] ?? catalog.find(w => w.id === id)?.on ?? false;
    }

    function patch(changes: var): void {
        data = Object.assign({}, data, changes);
        save.restart();
    }

    function setEnabled(id: string, on: bool): void {
        patch({
            enabled: Object.assign({}, data.enabled ?? {}, {
                [id]: on
            })
        });
    }

    // сетка (по умолчанию): карточки сами встают ровными колонками; свободно: тащи куда хочешь
    readonly property string layout: data.layout ?? "grid"

    function setLayout(mode: string): void {
        patch({
            layout: mode
        });
    }

    function position(id: string): var {
        if (layout !== "free")
            return null;
        return data.pos?.[id] ?? null;
    }

    function setPosition(id: string, x: real, y: real): void {
        patch({
            pos: Object.assign({}, data.pos ?? {}, {
                [id]: [Math.round(x), Math.round(y)]
            })
        });
    }

    function resetPositions(): void {
        patch({
            pos: {}
        });
    }

    // «15м чай», «2ч пары», «18:30 позвонить» ставят напоминание, остальное — просто заметка
    function addNote(raw: string): void {
        let text = raw.trim();
        if (!text)
            return;
        let due = 0;
        const rel = text.match(/^(\d{1,4})\s*(мин|м|m|ч|h)\s+(.+)$/i);
        const abs = text.match(/^(\d{1,2}):(\d{2})\s+(.+)$/);
        if (rel) {
            due = Date.now() + Number(rel[1]) * (/^(ч|h)$/i.test(rel[2]) ? 3600000 : 60000);
            text = rel[3];
        } else if (abs && Number(abs[1]) < 24 && Number(abs[2]) < 60) {
            const at = new Date();
            at.setHours(Number(abs[1]), Number(abs[2]), 0, 0);
            if (at.getTime() <= Date.now())
                at.setDate(at.getDate() + 1);
            due = at.getTime();
            text = abs[3];
        }
        patch({
            notes: notes.concat([
                {
                    text: text,
                    due: due,
                    done: false,
                    fired: false
                }
            ])
        });
    }

    function toggleNote(index: int): void {
        patch({
            notes: notes.map((n, i) => i === index ? Object.assign({}, n, {
                    done: !n.done
                }) : n)
        });
    }

    function removeNote(index: int): void {
        patch({
            notes: notes.filter((n, i) => i !== index)
        });
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", dir])

    FileView {
        id: file

        path: `${root.dir}/widgets.json`
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                root.data = JSON.parse(text());
            } catch (e) {
                console.warn("widgets.json:", e);
            }
            root.ready = true;
        }
        onLoadFailed: root.ready = true
    }

    Timer {
        id: save

        interval: 400
        onTriggered: file.setText(JSON.stringify(root.data, null, 2) + "\n")
    }

    Timer {
        interval: 5000
        running: root.ready
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const now = Date.now();
            const ripe = n => n.due > 0 && n.due <= now && !n.fired && !n.done;
            if (!root.notes.some(ripe))
                return;
            root.notes.filter(ripe).forEach(n => Quickshell.execDetached(["notify-send", "-a", "Northling", "-u", "critical", "Напоминалка nya~", n.text]));
            root.patch({
                notes: root.notes.map(n => ripe(n) ? Object.assign({}, n, {
                        fired: true
                    }) : n)
            });
        }
    }
}

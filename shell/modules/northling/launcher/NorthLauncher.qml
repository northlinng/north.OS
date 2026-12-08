pragma Singleton

// Данные для «>skin», «>pkg» и «>clip».
import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.modules.northling

Singleton {
    id: root

    readonly property var modes: ["skin", "pkg", "clip"]

    property string skinQuery
    property string pkgQuery
    property string clipQuery
    property var pkgFound: []
    property var clipLines: []
    property string pkgError
    // текст, с которым надо открыть лаунчер (Super+V → «>clip »)
    property string pendingText
    readonly property bool searching: debounce.running || pkgProc.running

    property string current

    signal requested

    function takePending(): string {
        const text = pendingText;
        pendingText = "";
        return text;
    }

    function run(command: var): void {
        if (command.length > 0)
            Quickshell.execDetached(command);
    }

    // вызывается при каждом изменении строки поиска
    function update(text: string): void {
        current = text;
        const prefix = GlobalConfig.launcher.actionPrefix;
        for (const mode of modes) {
            if (!text.startsWith(`${prefix}${mode} `))
                continue;
            const arg = text.slice(prefix.length + mode.length + 1).trim();
            if (mode === "skin") {
                skinQuery = arg.toLowerCase();
            } else if (mode === "clip") {
                clipQuery = arg.toLowerCase();
                if (!clipProc.running)
                    clipProc.running = true;
            } else if (arg !== pkgQuery) {
                pkgQuery = arg;
                pkgFound = [];
                pkgError = "";
                if (arg.length >= 2)
                    debounce.restart();
                else
                    debounce.stop();
            }
            return;
        }
    }

    function results(mode: string): var {
        const source = mode === "skin" ? skins : mode === "pkg" ? packages : clips;
        return [...source.instances];
    }

    Timer {
        id: debounce

        interval: 350
        onTriggered: {
            pkgProc.running = false;
            pkgProc.query = root.pkgQuery;
            pkgProc.running = true;
        }
    }

    Process {
        id: pkgProc

        property string query

        command: [`${NorthConfig.bin}/northling-pkg`, "search", query, "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                // пока искали, пользователь мог напечатать другое
                if (pkgProc.query !== root.pkgQuery || !text)
                    return;
                try {
                    const reply = JSON.parse(text);
                    root.pkgFound = reply.results;
                    root.pkgError = reply.error;
                } catch (e) {
                    root.pkgError = String(e);
                }
            }
        }
    }

    Process {
        id: clipProc

        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.clipLines = text.split("\n").filter(l => l.includes("\t")).slice(0, 200)
        }
    }

    Variants {
        id: skins

        model: NorthConfig.available.filter(s => `${s.id} ${s.title}`.toLowerCase().includes(root.skinQuery)).map(s => ({
                    name: s.title,
                    desc: s.tagline,
                    icon: s.icon,
                    badge: s.id === NorthConfig.skin ? Phrases.say("выбран", "выбран :3") : "",
                    command: [`${NorthConfig.bin}/northling-skin`, s.id]
                }))

        Entry {}
    }

    Variants {
        id: packages

        model: root.pkgFound.map(p => ({
                    name: p.name,
                    desc: p.desc,
                    icon: p.installed ? "check_circle" : p.repo === "aur" ? "group" : "deployed_code",
                    badge: p.installed ? "стоит" : p.repo === "aur" ? (p.outdated ? "AUR · устарел" : "AUR") : p.repo,
                    command: ["kitty", `${NorthConfig.bin}/northling-run`, "pkg", "install", p.name]
                }))

        Entry {}
    }

    Variants {
        id: clips

        model: root.clipLines.filter(l => l.toLowerCase().includes(root.clipQuery)).slice(0, 40).map(l => {
            const preview = l.slice(l.indexOf("\t") + 1);
            const image = preview.startsWith("[[ binary data");
            return {
                name: image ? "Картинка" : preview,
                desc: image ? preview.replace(/^\[\[ binary data |\]\]$/g, "") : "Enter — скопировать снова",
                icon: image ? "image" : "content_copy",
                // строку передаём аргументом, а не вставляем в код оболочки
                command: ["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "clip", l]
            };
        })

        Entry {}
    }
}

// Системный монитор north.OS: нагрузка CPU/RAM/диск, процессы с сортировкой, поиском и завершением.
// IPC: `caelestia shell sysmon toggle`.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.modules.northling
import qs.services

Scope {
    id: root

    property bool shown: false
    property var procs: []
    property string sortBy: "cpu"       // cpu | mem
    property string query: ""
    property int selPid: -1
    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 1
    property real diskUsed: 0
    property real diskTotal: 1
    property var cpuHist: []
    property real prevIdle: 0
    property real prevTotal: 0
    property string toast: ""

    // мгновенная загрузка процессов: два замера /proc за 0.6 с (ps показывает среднее за всё время жизни)
    readonly property string sampler: `import os,time,json
def snap():
    d={}
    for p in os.listdir('/proc'):
        if p.isdigit():
            try:
                f=open('/proc/%s/stat'%p).read()
                i=f.rindex(')'); r=f[i+2:].split()
                d[int(p)]=(f[f.index('(')+1:i],int(r[11])+int(r[12]))
            except Exception: pass
    return d
a=snap(); t=time.time(); time.sleep(0.6); b=snap(); dt=time.time()-t
hz=os.sysconf('SC_CLK_TCK'); pg=os.sysconf('SC_PAGE_SIZE')//1024
tot=1
for l in open('/proc/meminfo'):
    if l.startswith('MemTotal'): tot=int(l.split()[1]); break
out=[]
for p,(n,tk) in b.items():
    try: rss=int(open('/proc/%d/statm'%p).read().split()[1])*pg
    except Exception: continue
    out.append({'pid':p,'name':n,'cpu':round(max(0,tk-a.get(p,(0,tk))[1])/hz/dt*100,1),'rss':rss,'mem':round(rss/tot*100,1)})
print(json.dumps(out))`

    readonly property var shownProcs: {
        const q = query.toLowerCase();
        const l = procs.filter(p => q === "" || p.name.toLowerCase().includes(q) || String(p.pid).includes(q));
        l.sort((a, b) => sortBy === "cpu" ? b.cpu - a.cpu : b.mem - a.mem);
        return l.slice(0, 120);
    }

    function human(kb: real): string {
        const u = ["КБ", "МБ", "ГБ", "ТБ"];
        let v = kb, i = 0;
        while (v >= 1024 && i < 3) {
            v /= 1024;
            i++;
        }
        return v.toFixed(v < 10 ? 1 : 0) + " " + u[i];
    }

    function kill(force: bool): void {
        if (selPid < 0)
            return;
        Quickshell.execDetached(["kill", force ? "-9" : "-15", String(selPid)]);
        toast = (force ? "SIGKILL → " : "SIGTERM → ") + selPid;
        selPid = -1;
        toastT.restart();
    }

    Timer {
        id: toastT

        interval: 2200
        onTriggered: root.toast = ""
    }

    Timer {
        running: root.shown
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            ps.running = true;
            stat.running = true;
            mem.running = true;
            df.running = true;
        }
    }

    Process {
        id: ps

        command: ["python3", "-c", root.sampler]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.procs = JSON.parse(text);
                } catch (e) {}
            }
        }
    }
    Process {
        id: stat

        command: ["sh", "-c", "head -1 /proc/stat"]
        stdout: StdioCollector {
            onStreamFinished: {
                const a = text.trim().split(/\s+/).slice(1).map(Number);
                const idle = a[3] + (a[4] || 0);
                const total = a.reduce((x, y) => x + y, 0);
                if (root.prevTotal > 0) {
                    const dt = total - root.prevTotal;
                    root.cpu = dt > 0 ? 1 - (idle - root.prevIdle) / dt : 0;
                    root.cpuHist = root.cpuHist.concat([root.cpu]).slice(-40);
                }
                root.prevIdle = idle;
                root.prevTotal = total;
            }
        }
    }
    Process {
        id: mem

        command: ["sh", "-c", "grep -E '^(MemTotal|MemAvailable):' /proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = {};
                for (const l of text.split("\n")) {
                    const p = l.split(/[:\s]+/);
                    if (p.length > 1)
                        m[p[0]] = parseInt(p[1]);
                }
                root.memTotal = m.MemTotal || 1;
                root.memUsed = (m.MemTotal || 0) - (m.MemAvailable || 0);
            }
        }
    }
    Process {
        id: df

        command: ["df", "-Pk", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const a = text.trim().split("\n")[1]?.split(/\s+/);
                if (a) {
                    root.diskTotal = parseInt(a[1]);
                    root.diskUsed = parseInt(a[2]);
                }
            }
        }
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        target: "sysmon"
    }

    Variants {
        model: Quickshell.screens

        AppWindow {
            id: win

            required property ShellScreen modelData

            visible: root.shown && modelData === Quickshell.screens[0]
            heading: "Монитор системы"
            icon: "monitoring"
            onCloseRequested: root.shown = false
            implicitWidth: 960
            implicitHeight: 700

            headerExtra: [
                AppButton {
                    icon: "memory"
                    label: "CPU"
                    active: root.sortBy === "cpu"
                    onActivated: root.sortBy = "cpu"
                },
                AppButton {
                    icon: "developer_board"
                    label: "RAM"
                    active: root.sortBy === "mem"
                    onActivated: root.sortBy = "mem"
                }
            ]

            // три плитки
            Row {
                id: tiles

                width: parent.width
                height: 120
                spacing: 12

                Repeater {
                    model: [
                        { n: "Процессор", i: "memory", v: root.cpu, t: Math.round(root.cpu * 100) + "%", hist: true },
                        { n: "Память", i: "developer_board", v: root.memUsed / root.memTotal, t: `${root.human(root.memUsed)} из ${root.human(root.memTotal)}` },
                        { n: "Диск /", i: "storage", v: root.diskUsed / root.diskTotal, t: `${root.human(root.diskUsed)} из ${root.human(root.diskTotal)}` }
                    ]

                    Rectangle {
                        id: tile

                        required property var modelData
                        required property int index

                        width: (tiles.width - 24) / 3
                        height: tiles.height
                        radius: 26
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.06)

                        Stagger {
                            id: st

                            when: win.visible
                            index: tile.index
                            step: 80
                        }
                        opacity: st.value
                        transform: Translate {
                            y: (1 - st.value) * 20
                        }

                        MaterialIcon {
                            x: 16
                            y: 14
                            text: tile.modelData.i
                            color: Colours.palette.m3primary
                        }
                        StyledText {
                            x: 50
                            y: 16
                            text: tile.modelData.n
                            font.bold: true
                        }
                        StyledText {
                            anchors.right: parent.right
                            anchors.rightMargin: 16
                            y: 16
                            text: tile.modelData.t
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.7)
                            font.pixelSize: 13
                        }
                        Rectangle {
                            x: 16
                            y: 54
                            width: parent.width - 32
                            height: 10
                            radius: 5
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.12)

                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, tile.modelData.v))
                                height: parent.height
                                radius: 5
                                color: tile.modelData.v > 0.85 ? Colours.palette.m3error : Colours.palette.m3primary

                                Behavior on width {
                                    NumberAnimation {
                                        duration: 600
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }
                        }
                        // график загрузки CPU
                        Canvas {
                            id: graph

                            visible: tile.modelData.hist === true
                            x: 16
                            y: 72
                            width: parent.width - 32
                            height: 36
                            onPaint: {
                                const c = getContext("2d");
                                c.clearRect(0, 0, width, height);
                                const h = root.cpuHist;
                                if (h.length < 2)
                                    return;
                                c.strokeStyle = String(Colours.palette.m3primary);
                                c.lineWidth = 2;
                                c.beginPath();
                                h.forEach((v, i) => {
                                    const x = i / 39 * width, y = height - v * (height - 2) - 1;
                                    i === 0 ? c.moveTo(x, y) : c.lineTo(x, y);
                                });
                                c.stroke();
                            }
                            Connections {
                                function onCpuHistChanged() {
                                    graph.requestPaint();
                                }

                                target: root
                            }
                        }
                    }
                }
            }

            // поиск + действия
            Row {
                id: bar

                y: tiles.height + 14
                width: parent.width
                height: 40
                spacing: 8

                Rectangle {
                    width: parent.width - actionsRow.width - 8
                    height: 40
                    radius: 20
                    color: Qt.alpha(Colours.palette.m3onSurface, 0.07)
                    border.width: sInput.activeFocus ? 2 : 0
                    border.color: Colours.palette.m3primary

                    MaterialIcon {
                        id: sI

                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "search"
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.6)
                    }
                    TextInput {
                        id: sInput

                        anchors.left: sI.right
                        anchors.leftMargin: 6
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        color: Colours.palette.m3onSurface
                        font.pixelSize: 14
                        clip: true
                        onTextChanged: root.query = text

                        StyledText {
                            visible: sInput.text === ""
                            text: "Имя или PID"
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.4)
                        }
                    }
                }
                Row {
                    id: actionsRow

                    spacing: 6

                    AppButton {
                        icon: "close"
                        label: "Завершить"
                        enabled: root.selPid >= 0
                        onActivated: root.kill(false)
                    }
                    AppButton {
                        icon: "dangerous"
                        label: "Убить"
                        danger: true
                        enabled: root.selPid >= 0
                        onActivated: root.kill(true)
                    }
                }
            }

            // таблица процессов
            Rectangle {
                y: bar.y + bar.height + 12
                width: parent.width
                height: parent.height - y - 28
                radius: 24
                color: Qt.alpha(Colours.palette.m3onSurface, 0.05)
                clip: true

                ListView {
                    anchors.fill: parent
                    anchors.margins: 8
                    model: root.shownProcs
                    clip: true
                    spacing: 2
                    cacheBuffer: 400

                    delegate: Rectangle {
                        id: row

                        required property var modelData
                        required property int index
                        readonly property bool picked: root.selPid === modelData.pid

                        width: ListView.view.width
                        height: 36
                        radius: picked || rm.containsMouse ? 12 : 8
                        color: picked ? Qt.alpha(Colours.palette.m3primary, 0.24) : rm.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.08) : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }

                        StyledText {
                            x: 14
                            width: parent.width - 330
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: row.modelData.name
                            font.bold: row.picked
                            color: row.picked ? Colours.palette.m3primary : Colours.palette.m3onSurface
                        }
                        StyledText {
                            x: parent.width - 310
                            width: 70
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.pid
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.5)
                            font.pixelSize: 13
                        }
                        StyledText {
                            x: parent.width - 230
                            width: 70
                            horizontalAlignment: Text.AlignRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.cpu.toFixed(1) + "%"
                            color: row.modelData.cpu > 50 ? Colours.palette.m3error : Colours.palette.m3onSurface
                        }
                        StyledText {
                            x: parent.width - 150
                            width: 130
                            horizontalAlignment: Text.AlignRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.human(row.modelData.rss)
                        }
                        MouseArea {
                            id: rm

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.selPid = row.picked ? -1 : row.modelData.pid
                        }
                    }
                }
            }

            StyledText {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                text: root.toast !== "" ? root.toast : `Процессов: ${root.procs.length}`
                color: Qt.alpha(Colours.palette.m3onSurface, 0.55)
                font.pixelSize: 12
            }
        }
    }
}

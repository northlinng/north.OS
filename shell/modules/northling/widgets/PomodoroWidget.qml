// Помодоро: работа 25 минут, отдых 5, каждый четвёртый отдых длинный (15). Идея из end-4/dots-hyprland, код свой.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.northling

Column {
    id: root

    readonly property real wide: parent?.width ?? 0
    // фазы: [название, минут, цвет]
    readonly property var phases: [
        {
            name: "Работаем",
            min: 25
        },
        {
            name: "Отдых",
            min: 5
        },
        {
            name: "Длинный отдых",
            min: 15
        }
    ]
    property int phase: 0
    property int done: 0
    property bool running: false
    property real secs: phases[0].min * 60
    readonly property real total: phases[phase].min * 60
    readonly property color tint: phase === 0 ? Colours.palette.m3primary : Colours.palette.m3tertiary
    property real shown: secs / total

    function mmss(s: real): string {
        const t = Math.max(0, Math.ceil(s));
        const m = Math.floor(t / 60);
        return `${m < 10 ? "0" : ""}${m}:${t % 60 < 10 ? "0" : ""}${t % 60}`;
    }

    function next(): void {
        running = false;
        if (phase === 0) {
            done++;
            phase = done % 4 === 0 ? 2 : 1;
        } else {
            phase = 0;
        }
        secs = total;
    }

    function reset(): void {
        running = false;
        phase = 0;
        secs = total;
    }

    spacing: 10

    Behavior on shown {
        NumberAnimation {
            duration: 900
            easing.type: Easing.OutCubic
        }
    }

    Timer {
        interval: 1000
        running: root.running
        repeat: true
        onTriggered: {
            root.secs -= 1;
            if (root.secs <= 0) {
                const was = root.phase;
                Quickshell.execDetached(["notify-send", "-a", "Northling", was === 0 ? "Время отдыхать nya~" : "Пора за работу :3", was === 0 ? "Сделано подходов: " + (root.done + 1) : "Отдых закончился"]);
                root.next();
                root.running = true;
            }
        }
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 150
        height: 150

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: "transparent"
                strokeColor: Qt.alpha(root.tint, 0.2)
                strokeWidth: 9
                capStyle: ShapePath.RoundCap

                PathAngleArc {
                    centerX: 75
                    centerY: 75
                    radiusX: 68
                    radiusY: 68
                    startAngle: -90
                    sweepAngle: 360
                }
            }
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.tint
                strokeWidth: 9
                capStyle: ShapePath.RoundCap

                PathAngleArc {
                    centerX: 75
                    centerY: 75
                    radiusX: 68
                    radiusY: 68
                    startAngle: -90
                    sweepAngle: 360 * root.shown
                }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 0

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.mmss(root.secs)
                size: 36
                bold: true
                scale: root.running ? 1 : 0.94

                Behavior on scale {
                    SpringAnimation {
                        spring: 6
                        damping: 0.3
                    }
                }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.phases[root.phase].name
                size: 13
                color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10

        component Btn: Rectangle {
            id: b

            property string icon
            property bool main: false
            signal clicked

            width: main ? 64 : 44
            height: 44
            radius: 22
            color: main ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.12)
            scale: ma.pressed ? 0.88 : ma.containsMouse ? 1.08 : 1

            Behavior on scale {
                SpringAnimation {
                    spring: 7
                    damping: 0.3
                }
            }

            MaterialIcon {
                anchors.centerIn: parent
                text: b.icon
                fill: 1
                color: b.main ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            }
            MouseArea {
                id: ma

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: b.clicked()
            }
        }

        Btn {
            icon: "restart_alt"
            onClicked: root.reset()
        }
        Btn {
            main: true
            icon: root.running ? "pause" : "play_arrow"
            onClicked: root.running = !root.running
        }
        Btn {
            icon: "skip_next"
            onClicked: root.next()
        }
    }

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.done === 0 ? "подходов пока нет" : `подходов: ${root.done}`
        size: 12
        color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
    }
}

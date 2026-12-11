// «Море»: небо по времени суток, волны, кораблик. Клик по воде — круги, кораблик плывёт туда.
import QtQuick
import QtQuick.Shapes
import qs.modules.northling

Scene {
    id: root

    readonly property real horizon: height * 0.56
    property real hour: new Date().getHours() + new Date().getMinutes() / 60

    // 0 ночь · 1 рассвет · 2 день · 3 закат
    readonly property int part: !NorthConfig.dark ? 2 : hour < 5 || hour >= 21 ? 0 : hour < 9 ? 1 : hour < 17.5 ? 2 : 3
    readonly property var skies: [["#050b1f", "#10244a", "#24477a"], ["#33406e", "#b9799a", "#ffc58f"], ["#2f7fc4", "#74bce6", "#d3f0f4"], ["#2b2a60", "#c0597f", "#ffb36b"]]
    readonly property var waters: [["#10305a", "#04101f"], ["#3f6f8e", "#10304a"], ["#2f9fb4", "#0a4560"], ["#6a4f7c", "#171c40"]]
    readonly property var sunTints: ["#e8eefc", "#ffd9a0", "#fff3c4", "#ffc27a"]

    property real boatX: width * 0.34
    property real boatTarget: boatX
    property int facing: 1
    property real phase: 0

    // высота поверхности слоя i в точке x; рядом с курсором вода вздымается
    function surface(x: real, i: int): real {
        const amp = 6 + i * 4;
        let y = horizon + height * (0.015 + i * 0.1);
        y += Math.sin(x * (0.0105 - i * 0.0016) + phase * (0.7 + i * 0.28) + i * 1.7) * amp;
        y += Math.sin(x * 0.0041 - phase * (0.45 + i * 0.1)) * amp * 0.55;
        if (hovered && my > horizon) {
            const d = (x - sx) / 130;
            y -= Math.exp(-d * d) * (8 + i * 6);
        }
        return y;
    }

    function wavePoints(i: int): var {
        const pts = [Qt.point(0, height)];
        for (let x = 0; x <= width + 24; x += 24)
            pts.push(Qt.point(x, surface(x, i)));
        pts.push(Qt.point(width + 24, height));
        pts.push(Qt.point(0, height));
        return pts;
    }

    function press(x: real, y: real): void {
        if (y > horizon) {
            for (let i = 0; i < 3; i++)
                ring.createObject(fx, {
                    cx: x,
                    cy: y,
                    size: 130 + i * 70,
                    squash: 0.32,
                    delay: i * 190,
                    life: 1300,
                    "border.color": "#dff6ff"
                });
            boatTarget = Math.max(60, Math.min(width - 60, x));
        } else {
            floater.createObject(fx, {
                x: x - 20,
                y: y - 20,
                text: NorthConfig.phrases ? "〰 " + Phrases.random() : "〰",
                color: "white",
                "font.pixelSize": 24,
                rise: 90,
                drift: 40
            });
        }
    }

    onTick: dt => {
        phase += dt;
        const d = boatTarget - boatX;
        if (Math.abs(d) > 1) {
            facing = d > 0 ? 1 : -1;
            boatX += d * (1 - Math.exp(-dt * 0.7));
        }
    }

    Timer {
        running: true
        repeat: true
        interval: 60000
        onTriggered: root.hour = new Date().getHours() + new Date().getMinutes() / 60
    }

    Rectangle {
        width: parent.width
        height: root.horizon + root.height * 0.08
        gradient: Gradient {
            GradientStop {
                position: 0
                color: root.skies[root.part][0]
            }
            GradientStop {
                position: 0.58
                color: root.skies[root.part][1]
            }
            GradientStop {
                position: 0.92
                color: root.skies[root.part][2]
            }
        }
    }

    Repeater {
        model: root.part === 0 ? 90 : 0

        Rectangle {
            required property int index

            x: root.rand(0, root.width)
            y: root.rand(0, root.horizon * 0.8)
            width: index % 6 === 0 ? 3 : 2
            height: width
            radius: width / 2
            color: "white"
            opacity: 0.35 + 0.35 * Math.sin(root.time * (0.6 + index % 5 * 0.2) + index)
        }
    }

    // солнце или луна
    Item {
        id: sun

        readonly property real d: root.height * 0.13

        x: root.width * (root.part === 1 ? 0.24 : root.part === 3 ? 0.68 : 0.7) - d / 2 - (root.sx - root.width / 2) * 0.012
        y: (root.part === 2 || root.part === 0 ? root.height * 0.13 : root.horizon - d * 1.05)
        width: d
        height: d

        Glow {
            anchors.centerIn: parent
            size: sun.d * 3.4
            color: Qt.alpha(root.sunTints[root.part], 0.45)
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: root.sunTints[root.part]
            antialiasing: true
        }
    }

    // облака
    Repeater {
        model: 5

        Item {
            id: cloud

            required property int index
            readonly property real s: 0.6 + (index % 3) * 0.3

            x: ((index * root.width / 4.3 + root.phase * (5 + index * 2)) % (root.width + 320)) - 220
            y: root.height * (0.08 + (index * 29 % 17) / 60)
            opacity: root.part === 0 ? 0.1 : 0.42

            Repeater {
                model: [[0, 14, 90, 34], [30, -6, 74, 52], [72, 4, 80, 44], [112, 18, 70, 30]]

                Rectangle {
                    required property var modelData

                    x: modelData[0] * cloud.s
                    y: modelData[1] * cloud.s
                    width: modelData[2] * cloud.s
                    height: modelData[3] * cloud.s
                    radius: height / 2
                    color: "white"
                }
            }
        }
    }

    component Wave: Shape {
        id: wave

        required property int index

        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Qt.alpha("#e6fbff", 0.14 + wave.index * 0.03)
            strokeWidth: 1.5
            fillColor: {
                const top = Qt.color(root.waters[root.part][0]);
                const bottom = Qt.color(root.waters[root.part][1]);
                const t = wave.index / 3;
                return Qt.rgba(top.r + (bottom.r - top.r) * t, top.g + (bottom.g - top.g) * t, top.b + (bottom.b - top.b) * t, 1);
            }

            PathPolyline {
                // зависимость от phase и курсора заставляет пересчитать путь
                path: (root.phase, root.sx, root.hovered, root.wavePoints(wave.index))
            }
        }
    }

    Wave {
        index: 0
    }
    Wave {
        index: 1
    }

    // бумажный кораблик плывёт по второй волне
    Item {
        id: boat

        x: root.boatX
        y: (root.phase, root.surface(root.boatX, 1))
        rotation: (root.phase, Math.atan2(root.surface(root.boatX + 20, 1) - root.surface(root.boatX - 20, 1), 40) * 180 / Math.PI)

        Item {
            transform: Scale {
                xScale: root.facing
            }

            Shape {
                x: -46
                y: -70
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeWidth: -1
                    fillColor: "#fff8ee"

                    PathSvg {
                        path: "M46 0 L46 50 L12 50 Z"
                    }
                }
                ShapePath {
                    strokeWidth: -1
                    fillColor: "#e9ddd0"

                    PathSvg {
                        path: "M50 10 L50 50 L76 50 Z"
                    }
                }
                ShapePath {
                    strokeWidth: -1
                    fillColor: NorthConfig.color("tertiary", "#ffbe94")

                    PathSvg {
                        path: "M0 54 L94 54 L74 76 L20 76 Z"
                    }
                }
            }
        }
    }

    Wave {
        index: 2
    }
    Wave {
        index: 3
    }

    // дорожка света на воде
    Repeater {
        model: 16

        Rectangle {
            required property int index

            width: 18 + index * 7 + Math.sin(root.phase * 2 + index * 1.3) * 12
            height: 2.5
            radius: 1.25
            x: sun.x + sun.d / 2 - width / 2 + Math.sin(root.phase * 1.1 + index) * 10
            y: root.horizon + 16 + index * (root.height - root.horizon) / 19
            color: root.sunTints[root.part]
            opacity: 0.28 * (1 - index / 18)
        }
    }

    Item {
        id: fx

        anchors.fill: parent
    }

    Component {
        id: ring

        Ring {}
    }

    Component {
        id: floater

        Floater {}
    }
}

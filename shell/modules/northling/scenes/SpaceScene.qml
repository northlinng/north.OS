// «Космос»: звёзды в три слоя с параллаксом, планета с кольцом, кометы по клику.
import QtQuick
import QtQuick.Shapes
import qs.modules.northling

Scene {
    id: root

    readonly property color base: NorthConfig.color("background", "#070a1a")
    readonly property color blue: NorthConfig.color("primary", "#9fb4ff")
    readonly property color teal: NorthConfig.color("secondary", "#6fe3e6")
    readonly property color warm: NorthConfig.color("tertiary", "#ffb48f")
    readonly property bool light: !NorthConfig.dark
    readonly property real ox: sx - width / 2
    readonly property real oy: sy - height / 2

    property real nextShot: 4

    function comet(x: real, y: real, angle: real): void {
        shooter.createObject(fx, {
            startX: x,
            startY: y,
            angle: angle,
            reach: rand(420, 780),
            tint: [blue, teal, warm][Math.floor(Math.random() * 3)]
        });
    }

    function press(x: real, y: real): void {
        // летит от клика в сторону, где больше места
        comet(x, y, x < width / 2 ? rand(-35, 25) : rand(155, 215));
        ring.createObject(fx, {
            cx: x,
            cy: y,
            size: 90,
            life: 600,
            "border.color": blue
        });
    }

    onTick: dt => {
        nextShot -= dt;
        if (nextShot <= 0) {
            nextShot = rand(3, 9);
            comet(rand(0, width), rand(0, height * 0.4), rand(20, 160));
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.darker(root.base, 1.35)
            }
            GradientStop {
                position: 1
                color: Qt.tint(root.base, Qt.alpha(root.blue, 0.1))
            }
        }
    }

    // туманности
    Glow {
        size: root.width * 0.6
        color: Qt.alpha("#7b4dff", 0.22)
        x: root.width * 0.24 - size / 2 - root.ox * 0.012
        y: root.height * 0.3 - size / 2 - root.oy * 0.012
    }
    Glow {
        size: root.width * 0.46
        color: Qt.alpha(root.teal, 0.12)
        x: root.width * 0.7 - size / 2 - root.ox * 0.018
        y: root.height * 0.72 - size / 2 - root.oy * 0.018
    }
    Glow {
        size: root.width * 0.34
        color: Qt.alpha("#ff5fa8", 0.11)
        x: root.width * 0.56 - size / 2 - root.ox * 0.024
        y: root.height * 0.16 - size / 2 - root.oy * 0.024
    }

    Repeater {
        model: [
            {
                n: 150,
                size: 1.6,
                depth: 0.008,
                alpha: 0.55
            },
            {
                n: 70,
                size: 2.6,
                depth: 0.022,
                alpha: 0.8
            },
            {
                n: 22,
                size: 3.8,
                depth: 0.045,
                alpha: 1
            }
        ]

        Item {
            id: stars

            required property var modelData

            width: root.width
            height: root.height
            x: -root.ox * modelData.depth
            y: -root.oy * modelData.depth

            Repeater {
                model: stars.modelData.n

                Rectangle {
                    id: star

                    required property int index
                    readonly property bool twinkles: index % 4 === 0

                    x: root.rand(-40, root.width + 40)
                    y: root.rand(-30, root.height + 30)
                    width: stars.modelData.size * (0.6 + (index % 5) * 0.2)
                    height: width
                    radius: width / 2
                    color: index % 9 === 0 ? root.warm : index % 7 === 0 ? root.teal : "white"
                    opacity: stars.modelData.alpha

                    SequentialAnimation on opacity {
                        running: star.twinkles && root.running
                        loops: Animation.Infinite

                        NumberAnimation {
                            to: 0.15
                            duration: 700 + (star.index * 131) % 1900
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            to: stars.modelData.alpha
                            duration: 700 + (star.index * 197) % 1900
                            easing.type: Easing.InOutSine
                        }
                    }
                }
            }
        }
    }

    // планета с кольцом
    Item {
        id: planet

        readonly property real d: root.height * 0.24

        width: d
        height: d
        x: root.width * 0.74 - d / 2 - root.ox * 0.05
        y: root.height * 0.3 - d / 2 - root.oy * 0.05 + Math.sin(root.time * 0.35) * 9

        Glow {
            anchors.centerIn: parent
            size: planet.d * 2.1
            color: Qt.alpha(root.blue, 0.24)
        }

        component HalfRing: Shape {
            id: half

            required property real from

            anchors.fill: parent
            rotation: -17
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: Qt.alpha(root.warm, 0.75)
                strokeWidth: planet.d * 0.045
                fillColor: "transparent"
                capStyle: ShapePath.FlatCap

                PathAngleArc {
                    centerX: planet.d / 2
                    centerY: planet.d / 2
                    radiusX: planet.d * 0.86
                    radiusY: planet.d * 0.22
                    startAngle: half.from
                    sweepAngle: 180
                }
            }
        }

        HalfRing {
            from: 180
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            antialiasing: true
            rotation: -17
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Qt.lighter(root.blue, 1.15)
                }
                GradientStop {
                    position: 0.55
                    color: Qt.tint(root.blue, Qt.alpha("#7b4dff", 0.6))
                }
                GradientStop {
                    position: 1
                    color: Qt.darker("#3b2a82", 1.5)
                }
            }
        }

        HalfRing {
            from: 0
        }
    }

    // луна на орбите
    Rectangle {
        readonly property real a: root.time * 0.22

        width: root.height * 0.032
        height: width
        radius: width / 2
        color: Qt.tint("#cdd6f4", Qt.alpha(root.warm, 0.3))
        x: planet.x + planet.d / 2 + Math.cos(a) * planet.d * 1.25 - width / 2
        y: planet.y + planet.d / 2 + Math.sin(a) * planet.d * 0.42 - height / 2
        z: Math.sin(a) > 0 ? 1 : -1
        visible: z > 0 || Math.abs(Math.cos(a)) > 0.42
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
        id: shooter

        Item {
            id: shot

            property real startX
            property real startY
            property real angle
            property real reach
            property color tint
            property real p: 0

            x: startX + Math.cos(angle * Math.PI / 180) * reach * p
            y: startY + Math.sin(angle * Math.PI / 180) * reach * p
            rotation: angle
            transformOrigin: Item.TopLeft
            opacity: Math.min(1, p * 8) * Math.min(1, (1 - p) * 2.5)

            Rectangle {
                x: -width
                y: -1.5
                width: Math.min(190, shot.p * shot.reach)
                height: 3
                radius: 1.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal

                    GradientStop {
                        position: 0
                        color: "transparent"
                    }
                    GradientStop {
                        position: 1
                        color: shot.tint
                    }
                }
            }
            Glow {
                x: -size / 2
                y: -size / 2
                size: 30
                color: shot.tint
            }

            NumberAnimation on p {
                to: 1
                duration: 1100
                easing.type: Easing.OutQuad
                onFinished: shot.destroy()
            }
        }
    }
}

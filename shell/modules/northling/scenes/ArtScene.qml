// «Арт»: лист бумаги. Тяни мышкой — рисуешь, клик — клякса. Всё понемногу тает.
import QtQuick
import QtQuick.Shapes
import qs.modules.northling

Scene {
    id: root

    readonly property color paper: NorthConfig.color("background", "#f6efe1")
    readonly property color ink: NorthConfig.color("text", "#2f2a3a")
    readonly property var paints: [NorthConfig.color("primary", "#6a4fc4"), NorthConfig.color("secondary", "#2f7d8c"), NorthConfig.color("tertiary", "#c2486f"), "#e7a33e", "#4f9a62"]

    property int paintIndex: 0
    property var stroke: null
    property point down
    property bool moved
    property real nextPlane: 6

    function press(x: real, y: real): void {
        down = Qt.point(x, y);
        moved = false;
        stroke = null;
    }

    function drag(x: real, y: real): void {
        if (!moved && Math.hypot(x - down.x, y - down.y) < 6)
            return;
        moved = true;
        if (!stroke) {
            stroke = line.createObject(ink_, {
                colour: paints[paintIndex++ % paints.length]
            });
            stroke.points = [down];
        }
        const last = stroke.points[stroke.points.length - 1];
        if (Math.hypot(x - last.x, y - last.y) >= 4)
            stroke.points = stroke.points.concat([Qt.point(x, y)]);
    }

    function release(): void {
        if (stroke)
            stroke.fade();
        else if (!moved)
            splat.createObject(ink_, {
                x: down.x,
                y: down.y,
                colour: paints[paintIndex++ % paints.length]
            });
        stroke = null;
    }

    onTick: dt => {
        nextPlane -= dt;
        if (nextPlane <= 0) {
            nextPlane = rand(11, 24);
            plane.createObject(planes, {
                baseY: rand(height * 0.1, height * 0.6),
                dir: Math.random() < 0.5 ? 1 : -1
            });
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.paper
    }

    // тетрадная сетка точками
    Repeater {
        model: Math.floor(root.width / 40) * Math.floor(root.height / 40)

        Rectangle {
            required property int index
            readonly property int cols: Math.max(1, Math.floor(root.width / 40))

            x: 20 + (index % cols) * 40
            y: 20 + Math.floor(index / cols) * 40
            width: 2
            height: 2
            radius: 1
            color: Qt.alpha(root.ink, 0.16)
        }
    }

    // акварельные пятна по углам
    Glow {
        size: root.height * 0.9
        color: Qt.alpha(root.paints[2], 0.2)
        x: -size * 0.35
        y: -size * 0.3 + Math.sin(root.time * 0.2) * 14
    }
    Glow {
        size: root.height
        color: Qt.alpha(root.paints[1], 0.18)
        x: root.width - size * 0.62
        y: root.height - size * 0.66 + Math.cos(root.time * 0.17) * 16
    }
    Glow {
        size: root.height * 0.6
        color: Qt.alpha(root.paints[3], 0.18)
        x: root.width * 0.62 + Math.sin(root.time * 0.13) * 20
        y: -size * 0.45
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.4
        text: NorthConfig.phrases ? "нарисуй что-нибудь ^w^" : "нарисуй что-нибудь"
        font.family: "Caveat"
        font.pixelSize: 58
        rotation: -3
        color: Qt.alpha(root.ink, 0.38)
    }

    Item {
        id: planes

        anchors.fill: parent
    }

    Item {
        id: ink_

        anchors.fill: parent
    }

    Component {
        id: line

        Shape {
            id: shape

            property var points: []
            property color colour

            function fade(): void {
                fader.start();
            }

            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            opacity: 0.88

            ShapePath {
                strokeColor: shape.colour
                strokeWidth: 6
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathPolyline {
                    path: shape.points
                }
            }

            SequentialAnimation {
                id: fader

                onFinished: shape.destroy()

                PauseAnimation {
                    duration: 14000
                }
                NumberAnimation {
                    target: shape
                    property: "opacity"
                    to: 0
                    duration: 4000
                }
            }
        }
    }

    Component {
        id: splat

        Item {
            id: blot

            property color colour

            Component.onCompleted: {
                const parts = [[0, 0, root.rand(34, 62)]];
                for (let i = 0; i < 11; i++) {
                    const a = root.rand(0, Math.PI * 2), r = root.rand(20, 66);
                    parts.push([Math.cos(a) * r, Math.sin(a) * r, root.rand(6, i < 4 ? 30 : 14)]);
                }
                drops.model = parts;
            }

            Item {
                opacity: 0.7
                layer.enabled: true
                layer.smooth: true
                x: -110
                y: -110
                width: 220
                height: 220

                Repeater {
                    id: drops

                    Rectangle {
                        required property var modelData

                        x: 110 + modelData[0] - width / 2
                        y: 110 + modelData[1] - height / 2
                        width: modelData[2]
                        height: width
                        radius: width / 2
                        color: blot.colour
                        antialiasing: true
                    }
                }
            }

            NumberAnimation on scale {
                from: 0.2
                to: 1
                duration: 420
                easing.type: Easing.OutBack
                easing.overshoot: 2.4
            }
            SequentialAnimation on opacity {
                PauseAnimation {
                    duration: 12000
                }
                NumberAnimation {
                    to: 0
                    duration: 4000
                }
                ScriptAction {
                    script: blot.destroy()
                }
            }
        }
    }

    // бумажный самолётик
    Component {
        id: plane

        Item {
            id: flyer

            property real baseY
            property int dir: 1
            property real p: 0

            x: dir > 0 ? -90 + p * (root.width + 180) : root.width + 90 - p * (root.width + 180)
            y: baseY + Math.sin(p * 9) * 46
            rotation: dir * Math.cos(p * 9) * 11

            Shape {
                preferredRendererType: Shape.CurveRenderer
                transform: Scale {
                    xScale: flyer.dir
                }

                ShapePath {
                    strokeColor: Qt.alpha(root.ink, 0.65)
                    strokeWidth: 1.5
                    fillColor: "#ffffff"
                    joinStyle: ShapePath.RoundJoin

                    PathSvg {
                        path: "M-34 -14 L34 0 L-34 14 L-20 0 Z M-20 0 L34 0"
                    }
                }
            }

            NumberAnimation on p {
                to: 1
                duration: 11000
                running: root.running
                onFinished: flyer.destroy()
            }
        }
    }
}

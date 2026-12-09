// «Классика»: мыльные пузыри, которые уворачиваются от курсора и лопаются в сердечки.
import QtQuick
import qs.services
import qs.modules.northling

Scene {
    id: root

    // на нарисованных обоях сцена не закрывает рисунок, а только дополняет его
    readonly property bool overArt: /\/northling-classic-[a-z-]+\.(jpg|webp|png)$/.test(Wallpapers.current)
    readonly property color base: NorthConfig.color("background", "#150f2e")
    readonly property color pink: NorthConfig.color("tertiary", "#ff9ed2")
    readonly property color lilac: NorthConfig.color("primary", "#c4a7ff")
    readonly property color sky: NorthConfig.color("secondary", "#8cc8ff")

    function burst(x: real, y: real, n: int): void {
        for (let i = 0; i < n; i++)
            floater.createObject(fx, {
                x: x + rand(-26, 26),
                y: y + rand(-20, 20),
                text: Math.random() < 0.75 ? "♥" : "✦",
                color: [pink, lilac, sky][i % 3],
                "font.pixelSize": rand(16, 34),
                rise: rand(60, 170),
                drift: rand(-70, 70),
                life: rand(900, 1700)
            });
        if (NorthConfig.phrases)
            floater.createObject(fx, {
                x: x - 24,
                y: y - 30,
                text: Phrases.random(),
                color: Qt.lighter(pink, 1.15),
                "font.pixelSize": 30,
                rise: 150,
                life: 1900
            });
    }

    function press(x: real, y: real): void {
        for (let i = bubbles.count - 1; i >= 0; i--) {
            const b = bubbles.itemAt(i);
            if (b && Math.hypot(b.cx - x, b.cy - y) <= b.r + 6) {
                ring.createObject(fx, {
                    cx: b.cx,
                    cy: b.cy,
                    size: b.r * 3.2,
                    life: 550,
                    "border.color": b.tint
                });
                burst(b.cx, b.cy, 9);
                b.respawn();
                return;
            }
        }
        burst(x, y, 4);
    }

    onTick: dt => {
        for (let i = 0; i < bubbles.count; i++)
            bubbles.itemAt(i)?.step(dt);
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.overArt
        gradient: Gradient {
            GradientStop {
                position: 0
                color: root.base
            }
            GradientStop {
                position: 0.62
                color: Qt.tint(root.base, Qt.alpha(root.lilac, 0.2))
            }
            GradientStop {
                position: 1
                color: Qt.tint(root.base, Qt.alpha(root.pink, 0.42))
            }
        }
    }

    Glow {
        visible: !root.overArt
        size: root.height * 1.1
        color: Qt.alpha(root.pink, 0.2)
        x: root.width * 0.78 - size / 2 - (root.sx - root.width / 2) * 0.02
        y: root.height * 0.82 - size / 2
    }
    Glow {
        visible: !root.overArt
        size: root.height
        color: Qt.alpha(root.sky, 0.14)
        x: root.width * 0.16 - size / 2 - (root.sx - root.width / 2) * 0.035
        y: root.height * 0.2 - size / 2
    }

    // облака внизу
    Repeater {
        model: root.overArt ? 0 : 14

        Rectangle {
            required property int index
            readonly property real d: root.width * (0.11 + (index * 37 % 11) / 120)

            width: d
            height: d
            radius: d / 2
            x: index / 13 * root.width - d / 2 + Math.sin(root.time * 0.25 + index) * 14
            y: root.height - d * (0.32 + (index % 3) * 0.06) + Math.sin(root.time * 0.4 + index * 2) * 7
            color: Qt.tint(root.base, Qt.alpha(index % 2 ? root.pink : root.lilac, 0.3 + (index % 3) * 0.05))
            opacity: 0.75
        }
    }

    Repeater {
        id: bubbles

        model: root.overArt ? 0 : 22

        Item {
            id: bubble

            required property int index
            property real r: 30
            property real cx
            property real cy
            property real vx
            property real vy
            property real speed
            property color tint: root.lilac

            function init(atBottom: bool): void {
                r = root.overArt ? root.rand(8, 28) : root.rand(14, 58);
                speed = root.rand(14, 34);
                cx = root.rand(0, root.width);
                cy = atBottom ? root.height + r + root.rand(0, 200) : root.rand(0, root.height);
                vx = 0;
                vy = 0;
                tint = [root.lilac, root.pink, root.sky][index % 3];
            }

            function respawn(): void {
                init(true);
                grow.restart();
            }

            function step(dt: real): void {
                if (!placed)
                    return;
                const dx = cx - root.mx, dy = cy - root.my;
                const dist = Math.hypot(dx, dy) || 1;
                if (root.hovered && dist < r + 110 && dist > r) {
                    const push = (r + 110 - dist) * 5 * dt;
                    vx += dx / dist * push;
                    vy += dy / dist * push;
                }
                const damp = Math.exp(-dt * 1.8);
                vx *= damp;
                vy *= damp;
                cx += (vx + Math.sin(root.time * 0.7 + index) * 9) * dt;
                cy += (vy - speed) * dt;
                if (cy < -r - 10 || cx < -r - 60 || cx > root.width + r + 60)
                    init(true);
            }

            x: cx - r
            y: cy - r
            width: r * 2
            height: r * 2

            // размер экрана приходит не сразу: расставляем, когда он известен
            property bool placed: false

            function place(): void {
                if (!placed && root.width > 0 && root.height > 0) {
                    placed = true;
                    init(false);
                }
            }

            Component.onCompleted: place()

            Connections {
                function onWidthChanged(): void {
                    bubble.place();
                }

                function onHeightChanged(): void {
                    bubble.place();
                }

                target: root
            }

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: Qt.alpha(bubble.tint, 0.07)
                border.width: 1.5
                border.color: Qt.alpha(bubble.tint, 0.55)
                antialiasing: true
            }
            Rectangle {
                x: parent.width * 0.2
                y: parent.height * 0.17
                width: parent.width * 0.28
                height: parent.height * 0.15
                radius: height / 2
                rotation: -38
                color: Qt.alpha("white", 0.5)
                antialiasing: true
            }

            NumberAnimation {
                id: grow

                target: bubble
                property: "scale"
                from: 0
                to: 1
                duration: 600
                easing.type: Easing.OutBack
            }
        }
    }

    Item {
        id: fx

        anchors.fill: parent
    }

    Component {
        id: floater

        Floater {}
    }

    Component {
        id: ring

        Ring {}
    }
}

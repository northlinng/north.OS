// Общая основа живых сцен: время, курсор, нажатия.
import QtQuick

Item {
    id: root

    property bool running: true
    // курсор в координатах сцены; пока мыши нет — центр экрана
    property real mx: width / 2
    property real my: height / 2
    property bool hovered: false
    // тот же курсор, но догоняющий пружиной: для параллакса и мягкого следования
    property real sx: width / 2
    property real sy: height / 2
    property real time: 0

    signal tick(real dt)

    function press(x: real, y: real): void {
    }

    function drag(x: real, y: real): void {
    }

    function release(): void {
    }

    function rand(a: real, b: real): real {
        return a + Math.random() * (b - a);
    }

    clip: true

    FrameAnimation {
        running: root.running && root.visible
        onTriggered: {
            const dt = Math.min(frameTime, 0.05);
            const k = 1 - Math.exp(-dt * 6);
            root.sx += (root.mx - root.sx) * k;
            root.sy += (root.my - root.sy) * k;
            root.time += dt;
            root.tick(dt);
        }
    }
}

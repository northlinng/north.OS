// Помощник для появления: value плавно идёт 0 → 1 с пружинным «перелётом», когда `when` становится истиной.
// Элементы идут по очереди: задержка = index * step. Использование:
//   Stagger { id: pop; when: win.visible; index: 3 }   →   opacity: pop.value; scale: 0.88 + 0.12 * pop.value
import QtQuick

Item {
    id: root

    property bool when: false
    property int index: 0
    property int step: 50
    property int duration: 460
    property real overshoot: 1.3
    property real value: 0

    visible: false
    width: 0
    height: 0

    onWhenChanged: {
        seq.stop();
        if (when)
            seq.restart();
        else
            value = 0;
    }
    Component.onCompleted: {
        if (when)
            seq.restart();
    }

    SequentialAnimation {
        id: seq

        PauseAnimation {
            duration: Math.min(root.index, 24) * root.step
        }
        NumberAnimation {
            target: root
            property: "value"
            from: 0
            to: 1
            duration: root.duration
            easing.type: Easing.OutBack
            easing.overshoot: root.overshoot
        }
    }
}

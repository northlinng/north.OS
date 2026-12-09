import QtQuick
import qs.services
import qs.modules.northling

Column {
    id: root

    readonly property var ru: Qt.locale("ru_RU")
    readonly property string greeting: {
        const h = Time.hours;
        const word = h < 5 ? "доброй ночи" : h < 12 ? "доброе утро" : h < 18 ? "добрый день" : "добрый вечер";
        return NorthConfig.phrases ? `${word} ^w^` : word;
    }

    spacing: 2

    Row {
        spacing: 8

        Label {
            id: big

            text: Time.format("HH:mm")
            size: 82
            bold: true
            transformOrigin: Item.Left
            onTextChanged: pulse.restart()

            SequentialAnimation {
                id: pulse

                NumberAnimation {
                    target: big
                    property: "scale"
                    to: 1.07
                    duration: 140
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: big
                    property: "scale"
                    to: 1
                    duration: 520
                    easing.type: Easing.OutElastic
                    easing.amplitude: 1.1
                }
            }
        }
        Label {
            id: secs

            anchors.baseline: big.baseline
            text: Time.format("ss")
            size: 24
            bold: true
            transformOrigin: Item.BottomLeft
            onTextChanged: tick.restart()

            NumberAnimation {
                id: tick

                target: secs
                property: "scale"
                from: 1.3
                to: 1
                duration: 380
                easing.type: Easing.OutBack
                easing.overshoot: 2
            }
            color: Colours.palette.m3tertiary
        }
    }
    Label {
        text: Time.date.toLocaleDateString(root.ru, "dddd, d MMMM")
        size: 18
        bold: true
        color: Colours.palette.m3primary
    }
    Label {
        text: root.greeting
        color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
    }
    Item {
        width: 1
        height: 6
    }
    Bar {
        width: root.parent?.width ?? 0
        value: (Time.hours * 60 + Time.minutes) / 1440
    }
    Label {
        text: `прошло ${Math.round((Time.hours * 60 + Time.minutes) / 14.4)}% дня`
        size: 12
        color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
    }
}

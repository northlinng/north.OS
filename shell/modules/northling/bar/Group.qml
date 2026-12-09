// Пилюля-группа панели.
import QtQuick
import qs.modules.northling
import qs.services

Rectangle {
    id: root

    property real pad: 10
    property alias spacing: row.spacing
    default property alias content: row.data

    property int order: 0

    Stagger {
        id: pop

        when: true
        index: root.order
        step: 110
        duration: 640
        overshoot: 1.5
    }

    opacity: pop.value
    transform: Translate {
        y: (1 - pop.value) * 26
    }
    scale: hover.hovered ? 1.025 : 1

    Behavior on scale {
        SpringAnimation {
            spring: 6
            damping: 0.34
        }
    }
    HoverHandler {
        id: hover
    }

    implicitWidth: row.width + pad * 2
    implicitHeight: 40
    radius: 14
    color: Colours.tPalette.m3surfaceContainer

    Row {
        id: row

        x: root.pad
        height: root.height
        spacing: 10
    }
}

// Загрузка процессора, памяти и видеокарты колечками с числами.
pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

Row {
    id: root

    height: parent?.height ?? 40
    spacing: 10

    ServiceRef {
        service: Cpu
    }
    ServiceRef {
        service: Memory
    }
    ServiceRef {
        service: Gpu
    }

    component Meter: Row {
        id: meter

        property real value
        property string icon
        property color tint

        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Ring {
            anchors.verticalCenter: parent.verticalCenter
            value: meter.value
            icon: meter.icon
            tint: meter.value > 0.9 ? Colours.palette.m3error : meter.tint
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            text: Math.round((meter.value || 0) * 100)
            font: Tokens.font.label.builders.large.weight(Font.Bold).build()
        }
    }

    Meter {
        value: Cpu.percentage
        icon: "memory"
        tint: Colours.palette.m3primary
    }
    Meter {
        value: Memory.percentage
        icon: "memory_alt"
        tint: Colours.palette.m3secondary
    }
    Meter {
        visible: Gpu.type !== GpuType.None
        value: Gpu.percentage
        icon: "developer_board"
        tint: Colours.palette.m3tertiary
    }
}

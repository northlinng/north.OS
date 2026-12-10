pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Caelestia.Services
import qs.services

Column {
    id: root

    readonly property real wide: parent?.width ?? 0

    function speed(bytes: real): string {
        if (bytes >= 1048576)
            return `${(bytes / 1048576).toFixed(1)} МБ/с`;
        return `${Math.round(bytes / 1024)} КБ/с`;
    }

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
    ServiceRef {
        service: Storage
    }
    ServiceRef {
        service: NetworkUsage
    }

    component Meter: Column {
        id: meter

        property string name
        property string note
        property real value
        property color tint

        width: (root.wide - 14) / 2
        spacing: 3

        Label {
            text: meter.name
            size: 12
            color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
        }
        property real smooth: value
        property real shown: smooth

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: meter.smooth += (meter.value - meter.smooth) * 0.3
        }

        Behavior on shown {
            NumberAnimation {
                duration: 700
                easing.type: Easing.OutCubic
            }
        }

        Label {
            text: `${Math.round(meter.shown * 100)}%`
            size: 28
            bold: true
            color: meter.tint
        }
        Bar {
            width: meter.width
            value: meter.value
            tint: meter.tint
        }
        Label {
            width: meter.width
            text: meter.note
            size: 11
            color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
        }
    }

    Grid {
        columns: 2
        columnSpacing: 14
        rowSpacing: 10

        Meter {
            name: "Процессор"
            value: Cpu.percentage
            note: Cpu.temperature > 0 ? `${Math.round(Cpu.temperature)} °C` : "температура неизвестна"
            tint: Colours.palette.m3primary
        }
        Meter {
            name: "Память"
            value: Memory.percentage
            note: `${(Memory.used / 1048576).toFixed(1)} из ${(Memory.total / 1048576).toFixed(0)} ГБ`
            tint: Colours.palette.m3secondary
        }
        Meter {
            visible: Gpu.type !== GpuType.None
            name: "Видеокарта"
            value: Gpu.percentage
            note: Gpu.temperature > 0 ? `${Math.round(Gpu.temperature)} °C` : ""
            tint: Colours.palette.m3tertiary
        }
        Meter {
            name: "Диск"
            value: Storage.percentage
            note: "занято"
            tint: Colours.palette.m3primary
        }
    }
    Label {
        text: `↓ ${root.speed(NetworkUsage.downloadSpeed)}    ↑ ${root.speed(NetworkUsage.uploadSpeed)}`
        bold: true
        color: Colours.palette.m3secondary
    }
}

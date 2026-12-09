pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services
import qs.utils

Column {
    id: root

    readonly property var hours: Weather.hourlyForecast.filter(h => new Date(h.timestamp).getTime() > Time.date.getTime()).filter((h, i) => i % 2 === 0).slice(0, 5)

    // коды погоды Open-Meteo (WMO) по-русски
    function describe(code: int): string {
        if (code === 0)
            return "ясно";
        if (code <= 2)
            return "малооблачно";
        if (code === 3)
            return "пасмурно";
        if (code <= 48)
            return "туман";
        if (code <= 57)
            return "морось";
        if (code <= 67)
            return "дождь";
        if (code <= 77)
            return "снег";
        if (code <= 82)
            return "ливень";
        if (code <= 86)
            return "снегопад";
        return "гроза";
    }

    spacing: 8

    Component.onCompleted: Weather.reload()

    Timer {
        interval: 1800000
        running: true
        repeat: true
        onTriggered: Weather.reload()
    }

    Row {
        spacing: 14

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.icon
            color: Colours.palette.m3secondary
            fontStyle: Tokens.font.icon.builders.large.scale(1.8).build()
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter

            Label {
                text: Weather.temp
                size: 34
                bold: true
            }
            Label {
                width: (root.parent?.width ?? 0) - 90
                text: Weather.cc ? [Weather.city, root.describe(Number(Weather.cc.weatherCode))].filter(s => s).join(" · ") : "погода пока не загрузилась"
                color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
            }
        }
    }
    Label {
        visible: !!Weather.cc
        text: `ощущается ${Weather.feelsLike} · влажность ${Weather.humidity}% · ветер ${Math.round(Weather.windSpeed)} км/ч`
        size: 12
        color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
    }
    Row {
        visible: root.hours.length > 0

        Repeater {
            model: root.hours

            Column {
                id: slot

                required property var modelData

                width: (root.parent?.width ?? 0) / 5

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: `${slot.modelData.hour}:00`
                    size: 11
                    color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
                }
                MaterialIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Icons.getWeatherIcon(slot.modelData.weatherCode)
                    color: Colours.palette.m3secondary
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: `${slot.modelData.tempC}°`
                    bold: true
                }
            }
        }
    }
}

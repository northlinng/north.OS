// Пилюля-группа панели.
import QtQuick
import qs.services

Rectangle {
    id: root

    property real pad: 10
    property alias spacing: row.spacing
    default property alias content: row.data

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

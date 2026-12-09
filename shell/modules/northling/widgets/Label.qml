// Текст виджетов: тот же мягкий шрифт, размер задаётся в пикселях.
import QtQuick
import Caelestia.Config
import qs.services

Text {
    property int size: 14
    property bool bold: false

    color: Colours.palette.m3onSurface
    font.family: Tokens.font.body.medium.family
    font.pixelSize: Math.max(size, 12)
    font.weight: bold ? Font.ExtraBold : Font.Medium
    elide: Text.ElideRight
}

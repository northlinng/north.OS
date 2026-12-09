// Цитата: сама меняется раз в 10 минут, по клику — следующая.
import QtQuick
import qs.services

Item {
    id: root

    property int index: Math.floor(Math.random() * Quotes.all.length)
    readonly property var quote: Quotes.all[index % Quotes.all.length] ?? ({})

    function next(): void {
        swap.restart();
    }

    width: parent?.width ?? 0
    height: column.height

    Column {
        id: column

        width: root.width
        spacing: 6

        Label {
            width: parent.width
            text: root.quote.text ?? ""
            size: 21
            bold: true
            wrapMode: Text.WordWrap
        }
        Label {
            width: parent.width
            text: `— ${root.quote.author ?? ""}`
            color: Colours.palette.m3primary
        }
    }

    SequentialAnimation {
        id: swap

        NumberAnimation {
            target: column
            property: "opacity"
            to: 0
            duration: 180
        }
        ScriptAction {
            script: root.index = (root.index + 1 + Math.floor(Math.random() * (Quotes.all.length - 1))) % Quotes.all.length
        }
        NumberAnimation {
            target: column
            property: "opacity"
            to: 1
            duration: 300
        }
    }

    Timer {
        interval: 600000
        running: true
        repeat: true
        onTriggered: root.next()
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.next()
    }
}

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property var modelData
    required property var list

    implicitHeight: Tokens.sizes.launcher.itemHeight

    anchors.left: parent?.left
    anchors.right: parent?.right

    StateLayer {
        radius: Tokens.rounding.large
        onClicked: root.modelData?.onClicked(root.list)
    }

    MaterialIcon {
        id: icon

        anchors.left: parent.left
        anchors.leftMargin: Tokens.padding.large
        anchors.verticalCenter: parent.verticalCenter
        text: root.modelData?.icon ?? ""
        color: Colours.palette.m3primary
        fontStyle: Tokens.font.icon.builders.large.scale(1.2).build()
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: Tokens.spacing.medium
        anchors.right: pill.visible ? pill.left : parent.right
        anchors.rightMargin: Tokens.padding.medium
        anchors.verticalCenter: parent.verticalCenter

        StyledText {
            width: parent.width
            text: root.modelData?.name ?? ""
            font: Tokens.font.body.medium
            textFormat: Text.PlainText
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        StyledText {
            width: parent.width
            text: root.modelData?.desc ?? ""
            font: Tokens.font.body.small
            color: Colours.palette.m3outline
            textFormat: Text.PlainText
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    Rectangle {
        id: pill

        anchors.right: parent.right
        anchors.rightMargin: Tokens.padding.medium
        anchors.verticalCenter: parent.verticalCenter
        visible: label.text !== ""
        width: label.implicitWidth + 18
        height: label.implicitHeight + 6
        radius: height / 2
        color: Colours.palette.m3secondaryContainer

        StyledText {
            id: label

            anchors.centerIn: parent
            text: root.modelData?.badge ?? ""
            color: Colours.palette.m3onSecondaryContainer
            font: Tokens.font.label.medium
        }
    }
}

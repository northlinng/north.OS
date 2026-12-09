// Стеклянная карточка виджета: размытые обои за спиной, перетаскивание за шапку, крестик.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property string cardId
    required property Item backdrop
    required property Item bounds // в чьих границах лежит карточка
    required property real uiScale
    required property real defaultX
    required property real defaultY

    property string title
    property string icon
    readonly property var saved: Store.position(cardId)
    readonly property real pad: 18
    readonly property real foot: 12

    // fillBottom >= 0: карточка тянется вниз до этого отступа от низа области
    property real fillBottom: -1
    readonly property real room: height - body.y - foot

    default property alias content: body.data

    function homeX(): real {
        return Math.max(0, Math.min(saved?.[0] ?? defaultX, bounds.width - width));
    }

    function homeY(): real {
        return Math.max(0, Math.min(saved?.[1] ?? defaultY, bounds.height - height));
    }

    width: 340
    height: fillBottom >= 0 ? Math.max(150, bounds.height - fillBottom - (saved?.[1] ?? defaultY)) : header.height + body.height + foot * 2
    x: homeX()
    y: homeY()
    z: drag.active ? 10 : 1

    scale: drag.active ? 1.03 : 1

    Behavior on scale {
        SpringAnimation {
            spring: 4
            damping: 0.3
        }
    }

    NumberAnimation on opacity {
        from: 0
        to: 1
        duration: 450
        easing.type: Easing.OutCubic
    }

    Rectangle {
        id: mask

        anchors.fill: parent
        radius: 26
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: 48
        saturation: 0.25
        maskEnabled: true
        maskSource: mask
        source: ShaderEffectSource {
            sourceItem: root.backdrop
            sourceRect: Qt.rect(root.x * root.uiScale, root.y * root.uiScale, root.width * root.uiScale, root.height * root.uiScale)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: mask.radius
        color: Qt.alpha(Colours.palette.m3surface, Colours.light ? 0.66 : 0.6)
        border.width: 1
        border.color: Qt.alpha(Colours.light ? "black" : "white", 0.13)
    }

    // клики по самой карточке не должны долетать до сцены под ней
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
    }

    HoverHandler {
        id: hover
    }

    Item {
        id: header

        x: root.pad
        y: 6
        width: root.width - root.pad * 2
        height: 26

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon
                color: Colours.palette.m3primary
                fill: 1
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
                font: Tokens.font.label.builders.large.weight(Font.Bold).build()
            }
        }

        MouseArea {
            id: grip

            anchors.fill: parent
            cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            drag.target: root
            drag.minimumX: 0
            drag.minimumY: 0
            drag.maximumX: root.bounds.width - root.width
            drag.maximumY: root.bounds.height - root.height
            onReleased: {
                Store.setPosition(root.cardId, root.x, root.y);
                root.x = Qt.binding(() => root.homeX());
                root.y = Qt.binding(() => root.homeY());
            }
        }

        QtObject {
            id: drag

            readonly property bool active: grip.drag.active
        }

        MaterialIcon {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: "close"
            color: Qt.alpha(Colours.palette.m3onSurface, 0.84)
            opacity: hover.hovered ? 1 : 0

            Behavior on opacity {
                Anim {}
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: Store.setEnabled(root.cardId, false)
            }
        }
    }

    Item {
        id: body

        x: root.pad
        y: header.y + header.height + 4
        width: root.width - root.pad * 2
        height: childrenRect.height
    }
}

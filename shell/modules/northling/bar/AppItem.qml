// Один значок приложения: пружинное увеличение, подпрыгивание, точки открытых окон.
import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    property int size: 46
    property real zoom: 1
    property string label
    property int dots: 0
    property bool focused: false
    default property alias content: holder.data

    signal activated(int button)

    function bounce(): void {
        hop.restart();
    }

    width: size * smooth + 12
    height: size
    property real smooth: zoom

    Behavior on smooth {
        SpringAnimation {
            spring: 5
            damping: 0.4
            epsilon: 0.005
        }
    }

    Item {
        id: holder

        property real lift: 0

        width: root.size
        height: root.size
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: lift
        transformOrigin: Item.Bottom
        scale: root.smooth * (area.pressed ? 0.9 : 1)
    }

    SequentialAnimation {
        id: hop

        loops: 2

        NumberAnimation {
            target: holder
            property: "lift"
            to: 22
            duration: 220
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: holder
            property: "lift"
            to: 0
            duration: 420
            easing.type: Easing.OutBounce
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 3
        visible: root.dots > 0
        width: root.focused ? 18 : root.dots > 1 ? 11 : 5
        height: 5
        radius: 2.5
        color: root.focused ? Colours.palette.m3primary : Colours.palette.m3outline

        Behavior on width {
            Anim {}
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: root.size * (root.smooth - 1) + 20
        width: tip.implicitWidth + 22
        height: tip.implicitHeight + 10
        radius: height / 2
        color: Colours.palette.m3inverseSurface
        opacity: area.containsMouse ? 1 : 0
        scale: area.containsMouse ? 1 : 0.7
        visible: opacity > 0

        StyledText {
            id: tip

            anchors.centerIn: parent
            text: root.label
            color: Colours.palette.m3inverseOnSurface
            font: Tokens.font.label.large
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
        Behavior on scale {
            Anim {
                type: Anim.FastSpatial
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: e => root.activated(e.button)
    }
}

// Свой калькулятор в стиле системы (Super+=). Считает через libqalculate: скобки, проценты, функции, единицы.
// Печатать можно с клавиатуры, Enter считает, Esc закрывает. История ниже — нажми, чтобы вернуть.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.modules.northling
import qs.services

Scope {
    id: root

    property bool shown: false
    property string expr: ""
    property var history: []

    function press(key: string): void {
        if (key === "C")
            expr = "";
        else if (key === "⌫")
            expr = expr.slice(0, -1);
        else if (key === "=")
            commit();
        else
            expr += key;
    }

    function commit(): void {
        if (expr.trim() === "" || !Qalculator.rawResult)
            return;
        history = [{ q: expr, a: Qalculator.rawResult }].concat(history).slice(0, 12);
        expr = Qalculator.rawResult;
    }

    onExprChanged: {
        if (expr.trim() !== "")
            Qalculator.evalAsync(expr);
    }

    IpcHandler {
        function toggle(): void {
            root.shown = !root.shown;
        }

        target: "calculator"
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData

            screen: modelData
            visible: root.shown && modelData === Quickshell.screens[0]
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.namespace: "northling-calculator"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Colours.palette.m3scrim, 0.5)
                opacity: win.visible ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.shown = false
            }

            Rectangle {
                id: card

                anchors.centerIn: parent
                width: 360
                height: 620
                radius: 34
                color: Qt.alpha(Colours.palette.m3surface, 0.94)
                border.width: 1
                border.color: Qt.alpha(Colours.palette.m3onSurface, 0.12)
                scale: win.visible ? 1 : 0.9
                opacity: win.visible ? 1 : 0
                focus: win.visible

                Behavior on scale {
                    NumberAnimation {
                        duration: 260
                        easing.type: Easing.OutBack
                        easing.overshoot: 0.8
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 160
                    }
                }

                Keys.onEscapePressed: root.shown = false
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
                        root.commit();
                    else if (e.key === Qt.Key_Backspace)
                        root.press("⌫");
                    else if (e.key === Qt.Key_Delete)
                        root.press("C");
                    else if (e.text.length === 1 && /[0-9+\-*/().,%^ a-zA-Z]/.test(e.text))
                        root.expr += e.text === "," ? "." : e.text;
                    else
                        return;
                    e.accepted = true;
                }

                MouseArea {
                    anchors.fill: parent // клики по карточке не закрывают окно
                }

                // дисплей
                Item {
                    id: display

                    x: 20
                    y: 20
                    width: parent.width - 40
                    height: 96

                    StyledText {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideLeft
                        text: root.expr === "" ? "0" : root.expr
                        color: Qt.alpha(Colours.palette.m3onSurface, 0.7)
                        font.pixelSize: 24
                    }
                    StyledText {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideLeft
                        text: root.expr === "" ? "" : (Qalculator.rawResult || "…")
                        color: Colours.palette.m3primary
                        font.pixelSize: 42
                        font.bold: true
                    }
                }

                // клавиши
                Grid {
                    id: pad

                    x: 20
                    y: 130
                    columns: 4
                    spacing: 10

                    Repeater {
                        model: ["C", "(", ")", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "0", ".", "⌫", "="]

                        Rectangle {
                            id: key

                            required property string modelData
                            required property int index
                            readonly property bool op: ["÷", "×", "−", "+"].includes(modelData)
                            readonly property bool eq: modelData === "="

                            width: (pad.parent.width - 40 - 30) / 4
                            height: 58
                            radius: down.pressed ? 18 : 29
                            color: eq ? Colours.palette.m3primary : op ? Qt.alpha(Colours.palette.m3primary, 0.22) : Qt.alpha(Colours.palette.m3onSurface, modelData === "C" || modelData === "⌫" ? 0.14 : 0.08)
                            scale: down.pressed ? 0.92 : 1

                            Behavior on radius {
                                NumberAnimation {
                                    duration: 120
                                }
                            }
                            Behavior on scale {
                                SpringAnimation {
                                    spring: 7
                                    damping: 0.4
                                }
                            }

                            Stagger {
                                id: pop

                                when: win.visible
                                index: Math.floor(key.index / 4)
                                step: 40
                            }
                            opacity: pop.value
                            transform: Translate {
                                y: (1 - pop.value) * 18
                            }

                            StyledText {
                                anchors.centerIn: parent
                                text: key.modelData
                                color: key.eq ? Colours.palette.m3onPrimary : key.op ? Colours.palette.m3primary : Colours.palette.m3onSurface
                                font.pixelSize: 24
                                font.bold: key.op || key.eq
                            }
                            MouseArea {
                                id: down

                                property bool pressed: false

                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onPressed: pressed = true
                                onReleased: pressed = false
                                onCanceled: pressed = false
                                onClicked: root.press(key.modelData === "÷" ? "/" : key.modelData === "×" ? "*" : key.modelData === "−" ? "-" : key.modelData)
                            }
                        }
                    }
                }

                // история
                ListView {
                    x: 20
                    y: pad.y + pad.height + 14
                    width: parent.width - 40
                    height: parent.height - y - 18
                    clip: true
                    spacing: 4
                    model: root.history

                    delegate: Rectangle {
                        id: row

                        required property var modelData

                        width: ListView.view.width
                        height: 30
                        radius: 12
                        color: hov.containsMouse ? Qt.alpha(Colours.palette.m3onSurface, 0.08) : "transparent"

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.right: res.left
                            elide: Text.ElideRight
                            text: row.modelData.q
                            color: Qt.alpha(Colours.palette.m3onSurface, 0.6)
                            font.pixelSize: 14
                        }
                        StyledText {
                            id: res

                            anchors.verticalCenter: parent.verticalCenter
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            text: "= " + row.modelData.a
                            color: Colours.palette.m3primary
                            font.pixelSize: 14
                            font.bold: true
                        }
                        MouseArea {
                            id: hov

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.expr = row.modelData.a
                        }
                    }
                }
            }
        }
    }
}

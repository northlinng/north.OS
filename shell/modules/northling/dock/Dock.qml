// Пружинный док: закреплённые и запущенные приложения.
// Виден на пустом столе, под окнами прячется и выезжает, когда мышь у нижнего края.
// Клик — открыть/переключиться, средняя кнопка — новое окно, правая — закрепить/открепить.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.services
import qs.modules.northling

Variants {
    model: NorthConfig.dockEnabled ? Screens.screens : []

    StyledWindow {
        id: win

        required property ShellScreen modelData

        readonly property ScreenState screenState: ShellState.forScreen(modelData)
        readonly property var workspace: Hypr.monitorFor(modelData)?.activeWorkspace ?? null
        readonly property bool covered: (workspace?.lastIpcObject?.windows ?? 0) > 0
        readonly property bool fullscreen: workspace?.toplevels?.values.some(t => t.lastIpcObject.fullscreen > 1) ?? false
        // пока открыта нижняя панель оболочки, док не мешается
        readonly property bool busy: screenState?.launcher || screenState?.session || screenState?.utilities || fullscreen
        readonly property bool revealed: !busy && (!covered || hover.hovered || linger.running)

        screen: modelData
        name: "dock"
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay

        anchors.bottom: true
        implicitWidth: Math.max(400, dock.implicitWidth + 160)
        implicitHeight: 150
        visible: !fullscreen

        mask: Region {
            // спрятанный док ловит мышь только узкой полоской у края
            x: (win.width - width) / 2
            y: win.revealed ? win.height - height : win.height - 4
            width: dock.implicitWidth + 24
            height: win.revealed ? dock.implicitHeight + 22 : 4
        }

        Timer {
            id: linger

            interval: 450
        }

        // наведение ловит общий родитель: так значки под курсором тоже получают события
        Item {
            anchors.fill: parent

            HoverHandler {
                id: hover

                onHoveredChanged: {
                    if (!hovered)
                        linger.restart();
                }
            }

            DockBar {
                id: dock

                anchors.horizontalCenter: parent.horizontalCenter
                y: win.revealed ? win.height - height - 18 : win.height + 6
                opacity: win.revealed ? 1 : 0
                screenState: win.screenState

                Behavior on y {
                    SpringAnimation {
                        spring: 4.2
                        damping: 0.34
                        epsilon: 0.2
                    }
                }
                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }
        }
    }
}

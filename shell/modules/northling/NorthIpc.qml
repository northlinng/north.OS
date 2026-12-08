// caelestia shell northling open clip|skin|pkg — открыть лаунчер сразу в нужном режиме
import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.services
import qs.modules.northling.launcher

Scope {
    IpcHandler {
        function open(mode: string): void {
            const state = ShellState.forActive() ?? ShellState.forScreen(Screens.screens[0]);
            if (!state || !NorthLauncher.modes.includes(mode))
                return;
            const text = `${GlobalConfig.launcher.actionPrefix}${mode} `;
            if (state.launcher && NorthLauncher.current === text) {
                state.launcher = false;
                return;
            }
            NorthLauncher.pendingText = text;
            state.launcher = true;
            NorthLauncher.requested();
        }

        target: "northling"
    }
}

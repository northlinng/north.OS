// Строка лаунчера для скинов, пакетов и буфера обмена.
import QtQuick

QtObject {
    required property var modelData

    readonly property string name: modelData.name ?? ""
    readonly property string desc: modelData.desc ?? ""
    readonly property string icon: modelData.icon ?? "star"
    readonly property string badge: modelData.badge ?? ""
    readonly property var command: modelData.command ?? []

    function onClicked(list: var): void {
        list.screenState.launcher = false;
        NorthLauncher.run(command);
    }
}

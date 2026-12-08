pragma Singleton

// Все милые фразы в одном месте. Выключить: northling skin phrases off
import QtQuick
import Quickshell

Singleton {
    readonly property var pool: [":3", "UwU", "OwO", "nya~", "^w^", ">w<", "owo", "♡", "mrrp", "=^.^="]

    function random(): string {
        return pool[Math.floor(Math.random() * pool.length)];
    }

    // text — обычная надпись, cute — то же с каомодзи
    function say(text: string, cute: string): string {
        return NorthConfig.phrases ? cute : text;
    }
}

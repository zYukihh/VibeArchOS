pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Historial del portapapeles (texto e imágenes PNG/JPEG/WEBP).
// wl-paste --watch avisa por IPC; qs-clipboard-capture guarda el historial en
// ~/.cache/quickshell/clipboard.json y este FileView lo observa.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string historyFile: home + "/.cache/quickshell/clipboard.json"
    readonly property string captureBin: home + "/.local/bin/qs-clipboard-capture"

    property var entries: []
    property bool loaded: false

    function parse(raw) {
        let list = [];
        try {
            const v = JSON.parse(String(raw || "[]"));
            if (Array.isArray(v))
                list = v;
        } catch (e) {
            list = [];
        }
        root.entries = list;
        root.loaded = true;
    }

    function sync() {
        if (fileView)
            fileView.reload();
    }

    function copyText(text) {
        Quickshell.execDetached(["sh", "-c", 'printf %s "$1" | wl-copy', "sh", String(text || "")]);
    }

    function copyImage(path) {
        Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"', "sh", String(path || "")]);
    }

    function copyEntry(entry) {
        if (!entry)
            return;
        if (entry.type === "image" && entry.path)
            root.copyImage(entry.path);
        else
            root.copyText(entry.text || "");
        ShellState.closePanel();
    }

    function clearHistory() {
        Quickshell.execDetached([root.captureBin, "--clear"]);
    }

    function removeEntry(timestamp) {
        Quickshell.execDetached([root.captureBin, "--remove", String(timestamp)]);
    }

    function labelFor(entry) {
        if (!entry)
            return "";
        if (entry.type === "image")
            return "Imagen · " + String(entry.mime || "image/png");
        return String(entry.text || "").replace(/\s+/g, " ").trim();
    }

    function timeFor(ts) {
        const d = new Date(Number(ts) * 1000);
        if (isNaN(d.getTime()))
            return "";
        return Qt.formatDateTime(d, "dd/MM HH:mm");
    }

    FileView {
        id: fileView
        path: root.historyFile
        watchChanges: true
        printErrors: false
        onLoaded: root.parse(text())
        onFileChanged: reload()
    }

}

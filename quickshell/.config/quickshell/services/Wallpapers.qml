pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Datos del selector de fondos: ejecuta ~/.local/bin/wallpaper-list (con
// miniaturas para vídeos) y ~/.local/bin/wallpaper-set para aplicar.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string listBin: home + "/.local/bin/wallpaper-list"
    readonly property string setBin: home + "/.local/bin/wallpaper-set"

    property var categories: []
    property var assign: ({})
    property var activePath: ({})
    property string paletteOutput: ""
    property string focused: ""
    property bool loading: false
    property bool applying: false
    property string error: ""

    function parse(raw) {
        try {
            const d = JSON.parse(String(raw || "{}"));
            root.categories = Array.isArray(d.categories) ? d.categories : [];
            root.assign = d.assign && typeof d.assign === "object" ? d.assign : {};
            root.activePath = d.activePath && typeof d.activePath === "object" ? d.activePath : {};
            root.paletteOutput = String(d.paletteOutput || "");
            if (d.focused)
                root.focused = String(d.focused);
            root.error = "";
        } catch (e) {
            root.error = I18n.t("No se pudo leer la lista de fondos");
        }
    }

    function refresh(withThumbs) {
        if (listProc.running)
            return;
        listProc.command = withThumbs === false ? [root.listBin] : [root.listBin, "--thumbs"];
        root.loading = true;
        listProc.running = true;
    }

    function applyItem(item, monitorName) {
        if (!item || !item.path || root.applying)
            return;
        const mon = String(monitorName || root.focused || ShellState.focusedMonitorName || "focused");
        root.applying = true;
        applyProc.command = [root.setBin, mon, item.path];
        applyProc.running = true;
    }

    function applyRandom(categoryName, monitorName) {
        if (root.applying)
            return;
        const mon = String(monitorName || root.focused || ShellState.focusedMonitorName || "focused");
        root.applying = true;
        const args = [root.setBin, mon, "--random"];
        if (categoryName)
            args.push(categoryName);
        applyProc.command = args;
        applyProc.running = true;
    }

    function isActive(item, monitorName) {
        if (!item || !item.path)
            return false;
        const mon = String(monitorName || root.focused || ShellState.focusedMonitorName || "");
        const cur = root.activePath[mon];
        return cur !== undefined && String(cur) === String(item.path);
    }

    function countOf(cats) {
        let n = 0;
        for (const c of cats || []) {
            if (c && c.items)
                n += c.items.length;
        }
        return n;
    }

    Process {
        id: listProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false;
                root.parse(this.text);
            }
        }
        onExited: {
            if (root.loading)
                root.loading = false;
        }
    }

    Process {
        id: applyProc
        stdout: StdioCollector {
            onStreamFinished: {}
        }
        onExited: (code, status) => {
            root.applying = false;
            if (code === 0)
                root.refresh(false);
            else
                root.error = I18n.t("No se pudo aplicar el fondo");
        }
    }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brillo DDC/CI (o backlight) gestionado por ~/.config/hypr/scripts/brightness.sh.
// El script escribe el porcentaje en ~/.cache/quickshell/brightness; aquí se
// observa ese archivo y se aplica el valor del slider con un pequeño debounce.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string brightnessFile: home + "/.cache/quickshell/brightness"
    readonly property string script: home + "/.config/hypr/scripts/brightness.sh"

    property int value: 50
    property string monitor: ""
    property int _pending: -1

    function refresh() {
        if (root.statusProc && !root.statusProc.running)
            root.statusProc.running = true;
    }

    function setPercent(percent) {
        const v = Math.max(0, Math.min(100, Math.round(Number(percent) || 0)));
        root._pending = v;
        root.applyTimer.restart();
    }

    function applyNow() {
        const v = root._pending;
        root._pending = -1;
        if (v < 0)
            return;
        const p = root.setProc;
        p.command = [root.script, "set", String(v)];
        p.running = true;
    }

    function parseText(raw) {
        const lines = String(raw || "").trim().split("\n");
        const first = (lines[0] || "").trim();
        const m = first.match(/^(\d+)/);
        if (m) {
            const v = parseInt(m[1], 10);
            if (!isNaN(v))
                root.value = Math.max(0, Math.min(100, v));
        }
        const mon = first.match(/\(([^)]+)\)/);
        root.monitor = mon ? mon[1] : "";
    }

    FileView {
        path: root.brightnessFile
        watchChanges: true
        printErrors: false
        onLoaded: root.parseText(text())
        onFileChanged: reload()
    }

    Process {
        id: statusProc
        command: [root.script, "status"]
        stdout: SplitParser {
            onRead: line => root.parseText(line)
        }
        Component.onCompleted: running = true
    }

    Process {
        id: setProc
    }

    Timer {
        id: applyTimer
        interval: 180
        repeat: false
        onTriggered: root.applyNow()
    }

    Component.onCompleted: root.refresh()
}

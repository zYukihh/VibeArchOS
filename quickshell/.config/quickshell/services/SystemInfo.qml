pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU, RAM, temperatura y métricas extra desde ~/.local/bin/qs-sysinfo
// (una línea JSON cada 1,5 s). Guarda un historial corto para las gráficas
// del panel "system".
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    property real cpu: 0
    property real ram: 0
    property int temp: 0
    property real uptime: 0
    property real load1: 0
    property real swap: 0
    property int procs: 0
    property int cores: 0
    property string host: ""
    property bool ready: false

    property var cpuHistory: []
    property var ramHistory: []
    readonly property int historySize: 48

    function pushSample(cpuValue, ramValue) {
        const cpuNext = (root.cpuHistory || []).slice();
        const ramNext = (root.ramHistory || []).slice();
        cpuNext.push(Math.max(0, Math.min(100, Number(cpuValue) || 0)));
        ramNext.push(Math.max(0, Math.min(100, Number(ramValue) || 0)));
        while (cpuNext.length > root.historySize)
            cpuNext.shift();
        while (ramNext.length > root.historySize)
            ramNext.shift();
        root.cpuHistory = cpuNext;
        root.ramHistory = ramNext;
    }

    Process {
        id: proc
        command: [root.home + "/.local/bin/qs-sysinfo"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const d = JSON.parse(String(line).trim());
                    if (typeof d.cpu === "number")
                        root.cpu = d.cpu;
                    if (typeof d.ram === "number")
                        root.ram = d.ram;
                    if (typeof d.temp === "number")
                        root.temp = Math.round(d.temp);
                    if (typeof d.uptime === "number")
                        root.uptime = d.uptime;
                    if (typeof d.load1 === "number")
                        root.load1 = d.load1;
                    if (typeof d.swap === "number")
                        root.swap = d.swap;
                    if (typeof d.procs === "number")
                        root.procs = Math.round(d.procs);
                    if (typeof d.cores === "number")
                        root.cores = Math.round(d.cores);
                    if (typeof d.host === "string" && d.host !== "")
                        root.host = d.host;
                    if (typeof d.cpu === "number" && typeof d.ram === "number")
                        root.pushSample(d.cpu, d.ram);
                    root.ready = true;
                } catch (e) {}
            }
        }
        stderr: SplitParser {
            onRead: line => console.warn("[SysInfo] " + line)
        }
        onExited: (code, status) => {
            root.retry.restart();
        }
    }

    Timer {
        id: retry
        interval: 3000
        repeat: false
        onTriggered: {
            if (!proc.running)
                proc.running = true;
        }
    }

    Component.onCompleted: proc.running = true
}

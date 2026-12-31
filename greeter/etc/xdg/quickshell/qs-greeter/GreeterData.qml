pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Usuarios y sesiones gráficas disponibles, leídos por qs-greeter-info.
Singleton {
    id: root

    readonly property string infoBin: Quickshell.env("QS_GREETER_INFO") || "/usr/local/bin/qs-greeter-info"
    property var users: []
    property var sessions: []
    property string host: ""
    property bool loaded: false
    property string loadError: ""

    function parseLine(line) {
        const s = String(line || "").trim();
        if (s === "")
            return;
        try {
            const d = JSON.parse(s);
            root.users = Array.isArray(d.users) ? d.users : [];
            root.sessions = Array.isArray(d.sessions) ? d.sessions : [];
            root.host = typeof d.host === "string" ? d.host : "";
            root.loaded = true;
            root.loadError = "";
        } catch (e) {
            root.loadError = I18n.t("No se pudo interpretar la lista de usuarios/sesiones");
        }
    }

    Process {
        id: proc
        command: [root.infoBin]
        stdout: SplitParser {
            onRead: line => root.parseLine(line)
        }
        stderr: SplitParser {
            onRead: line => console.warn("[Greeter] qs-greeter-info: " + line)
        }
        onExited: (code, status) => {
            if (!root.loaded) {
                root.loadError = I18n.t("No se pudieron cargar usuarios y sesiones");
                retry.restart();
            }
        }
    }

    Timer {
        id: retry
        interval: 2500
        repeat: false
        onTriggered: {
            if (!root.loaded && !proc.running)
                proc.running = true;
        }
    }

    Component.onCompleted: {
        if (!proc.running)
            proc.running = true;
    }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Estado compartido de la interfaz: panel abierto, visibilidad de la barra,
// OSD y peticiones de bloqueo/suspensión.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string cacheDir: home + "/.cache/quickshell"
    readonly property string focusedMonitorName: {
        const fm = Hyprland.focusedMonitor;
        if (fm && fm.name)
            return String(fm.name);
        const screens = Quickshell.screens;
        if (screens && screens.length > 0)
            return String(screens[0].name || "");
        return "";
    }

    property string panel: ""
    property string panelScreen: ""
    property bool barHidden: false
    property bool dnd: false

    // OSD
    property string osdKind: ""
    property real osdValue: 0
    property bool osdMuted: false
    property int osdSeq: 0

    signal lockRequested()

    readonly property var panelNames: ["control", "notifications", "media", "calendar", "clipboard", "session", "settings", "switcher", "wallpaper", "notes", "system"]

    function togglePanel(name, screenName) {
        if (root.panelNames.indexOf(name) < 0)
            return;
        const target = String(screenName || root.focusedMonitorName || "");
        if (root.panel === name && root.panelScreen === target) {
            root.closePanel();
            return;
        }
        root.panel = name;
        root.panelScreen = target;
    }

    function openPanel(name, screenName) {
        if (root.panelNames.indexOf(name) < 0)
            return;
        root.panel = name;
        root.panelScreen = String(screenName || root.focusedMonitorName || "");
    }

    function closePanel() {
        root.panel = "";
        root.panelScreen = "";
    }

    function toggleBar() {
        root.barHidden = !root.barHidden;
    }

    function setBarHidden(value) {
        root.barHidden = value === true;
    }

    function showOsd(kind, value, muted) {
        root.osdKind = String(kind || "volume");
        root.osdValue = Math.max(0, Math.min(100, Number(value) || 0));
        root.osdMuted = muted === true;
        root.osdSeq++;
        osdTimer.restart();
    }

    function requestLock() {
        root.closePanel();
        root.lockRequested();
    }

    function requestLockAndSuspend() {
        root.requestLock();
        suspendTimer.restart();
    }

    Timer {
        id: osdTimer
        interval: 1700
        repeat: false
        onTriggered: {
            root.osdKind = "";
            root.osdSeq++;
        }
    }

    Timer {
        id: suspendTimer
        interval: 1300
        repeat: false
        onTriggered: Quickshell.execDetached(["systemctl", "suspend"])
    }
}

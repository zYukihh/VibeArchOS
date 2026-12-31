import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Comandos IPC del shell (`qs ipc call shell ...` o ~/.local/bin/qs-msg).
// Debe ser un objeto instanciado (hijo de ShellRoot), no un singleton.
Item {
    id: root

    function parseBool(text) {
        const s = String(text).toLowerCase();
        return s === "true" || s === "1" || s === "yes";
    }

    IpcHandler {
        target: "shell"

        function echo(msg: string): string {
            return String(msg);
        }

        function ping(): string {
            return "pong";
        }

        // Paneles genéricos
        function panel(name: string): string {
            ShellState.togglePanel(String(name), "");
            return ShellState.panel === name ? "open:" + name : "closed";
        }

        function panelOpen(name: string): string {
            ShellState.openPanel(String(name), "");
            return "open:" + ShellState.panel;
        }

        function panelClose(): string {
            ShellState.closePanel();
            return "closed";
        }

        function controlCenter(): string {
            return root.toggle("control");
        }

        function notifications(): string {
            return root.toggle("notifications");
        }

        function media(): string {
            return root.toggle("media");
        }

        function calendar(): string {
            return root.toggle("calendar");
        }

        function clipboard(): string {
            return root.toggle("clipboard");
        }

        function session(): string {
            return root.toggle("session");
        }

        function settings(): string {
            return root.toggle("settings");
        }

        function switcher(): string {
            return root.toggle("switcher");
        }

        function wallpaper(): string {
            return root.toggle("wallpaper");
        }

        function notes(): string {
            return root.toggle("notes");
        }

        function system(): string {
            return root.toggle("system");
        }

        // Barra
        function barToggle(): string {
            ShellState.toggleBar();
            return ShellState.barHidden ? "hidden" : "visible";
        }

        function barHide(): void {
            ShellState.setBarHidden(true);
        }

        function barShow(): void {
            ShellState.setBarHidden(false);
        }

        // OSD
        function osdVolume(percent: string, muted: string): void {
            ShellState.showOsd("volume", Number(percent), root.parseBool(muted));
        }

        function osdMic(percent: string, muted: string): void {
            ShellState.showOsd("mic", Number(percent), root.parseBool(muted));
        }

        function osdBrightness(percent: string): void {
            ShellState.showOsd("brightness", Number(percent), false);
        }

        // Sesión
        function lock(): void {
            ShellState.requestLock();
        }

        function lockSuspend(): void {
            ShellState.requestLockAndSuspend();
        }

        // Notificaciones / portapapeles
        function dndToggle(): string {
            Notifications.toggleDnd();
            return Notifications.dnd ? "on" : "off";
        }

        function clipboardReload(): string {
            Clipboard.sync();
            return "ok";
        }

        // Shell
        function reload(): void {
            Quickshell.reload(false);
        }

        function diag(): string {
            return "panel=" + ShellState.panel
                + " screen=" + ShellState.panelScreen
                + " barHidden=" + ShellState.barHidden
                + " dnd=" + Notifications.dnd
                + " history=" + Notifications.history.length
                + " popups=" + Notifications.popups.length
                + " osd=" + ShellState.osdKind + ":" + ShellState.osdValue + ":" + ShellState.osdMuted
                + " clipboard=" + Clipboard.entries.length
                + " brightness=" + Brightness.value
                + " temp=" + SystemInfo.temp + " cpu=" + Math.round(SystemInfo.cpu) + " ram=" + Math.round(SystemInfo.ram);
        }
    }

    function toggle(name) {
        ShellState.togglePanel(String(name), "");
        return ShellState.panel === name ? "open:" + name : "closed";
    }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Sistema de diseño del shell. La paleta la genera ~/.local/bin/wallpaper-theme
// a partir del fondo activo y se recarga en caliente desde theme.json.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string runtimeDir: home + "/.cache/wallpaper-theme"
    readonly property string themeFile: root.runtimeDir + "/theme.json"

    // Paleta de reserva (se sustituye al cargar theme.json).
    property color bgDeep: "#0a0810"
    property color bg: "#100c15"
    property color surface: "#16111d"
    property color surfaceAlt: "#201729"
    property color surfaceHigh: "#2c2039"
    property color surfaceTop: "#3b2d4c"
    property color fg: "#efeef1"
    property color fgDim: "#c9c4d2"
    property color muted: "#a79eb3"
    property color faint: "#7c7388"
    property color accent: "#f03849"
    property color accentHover: "#ff5566"
    property color accentPressed: "#d42a3b"
    property color accentSoft: "#5a1b2a"
    property color accentFg: "#12080c"
    property color secondary: "#d9b38c"
    property color tertiary: "#7fa9d6"
    property color success: "#94db9f"
    property color warning: "#eacf99"
    property color error: "#f08992"
    property color info: "#9cc1e3"
    property color outline: "#7d6e91"

    // Líneas, estados y superficies derivadas (alpha sobre la paleta activa).
    readonly property color line: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.065)
    readonly property color lineStrong: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.115)
    readonly property color border: root.line
    readonly property color borderStrong: root.lineStrong
    readonly property color lineAccent: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.42)
    readonly property color hover: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.052)
    readonly property color hoverStrong: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.085)
    readonly property color pressed: Qt.rgba(0, 0, 0, 0.22)
    readonly property color field: Qt.rgba(root.bgDeep.r, root.bgDeep.g, root.bgDeep.b, 0.62)
    readonly property color card: Qt.rgba(root.surfaceAlt.r, root.surfaceAlt.g, root.surfaceAlt.b, 0.52)
    readonly property color cardHover: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.045)
    readonly property color panelTop: Qt.rgba(root.surfaceAlt.r, root.surfaceAlt.g, root.surfaceAlt.b, 0.975)
    readonly property color panelBottom: Qt.rgba(root.bg.r, root.bg.g, root.bg.b, 0.985)
    readonly property color barTop: Qt.rgba(root.surfaceAlt.r, root.surfaceAlt.g, root.surfaceAlt.b, 0.84)
    readonly property color barBottom: Qt.rgba(root.bg.r, root.bg.g, root.bg.b, 0.90)
    readonly property color glass: Qt.rgba(root.surface.r, root.surface.g, root.surface.b, 0.86)
    readonly property color glassStrong: Qt.rgba(root.surface.r, root.surface.g, root.surface.b, 0.95)
    readonly property color glassTop: Qt.rgba(root.surfaceAlt.r, root.surfaceAlt.g, root.surfaceAlt.b, 0.92)
    readonly property color glassBottom: Qt.rgba(root.bg.r, root.bg.g, root.bg.b, 0.94)
    readonly property color scrim: Qt.rgba(root.bgDeep.r, root.bgDeep.g, root.bgDeep.b, 0.72)

    readonly property color accentSoftBg: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.12)
    readonly property color accentBorder: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.42)
    readonly property color accentGlow: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.24)
    readonly property color secondarySoft: Qt.rgba(root.secondary.r, root.secondary.g, root.secondary.b, 0.14)
    readonly property color successSoft: Qt.rgba(root.success.r, root.success.g, root.success.b, 0.13)
    readonly property color warningSoft: Qt.rgba(root.warning.r, root.warning.g, root.warning.b, 0.13)
    readonly property color errorSoft: Qt.rgba(root.error.r, root.error.g, root.error.b, 0.13)
    readonly property color errorBorder: Qt.rgba(root.error.r, root.error.g, root.error.b, 0.42)
    readonly property color infoSoft: Qt.rgba(root.info.r, root.info.g, root.info.b, 0.13)
    readonly property color borderRail: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.32)
    readonly property color track: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.095)

    readonly property string fontSans: "Adwaita Sans"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    // Geometría: contenida, con esquinas suaves pero no redondeadas en exceso.
    readonly property int radiusCard: 12
    readonly property int radiusTile: 8
    readonly property int radiusControl: 7
    readonly property int radiusChip: 5
    readonly property int radius: 12
    readonly property int radiusSmall: 6
    readonly property int gap: 8

    readonly property int barHeight: 38
    readonly property int barMargin: 7

    // Duraciones de animación (ms) para un movimiento discreto y uniforme.
    readonly property int motionFast: 110
    readonly property int motion: 170
    readonly property int motionSlow: 240

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function applyText(raw) {
        let obj;
        try {
            obj = JSON.parse(String(raw || "{}"));
        } catch (e) {
            console.warn("[Theme] theme.json inválido:", e);
            return;
        }
        const keys = ["bgDeep", "bg", "surface", "surfaceAlt", "surfaceHigh", "surfaceTop",
            "fg", "fgDim", "muted", "faint", "accent", "accentHover", "accentPressed",
            "accentSoft", "accentFg", "secondary", "tertiary", "success", "warning",
            "error", "info", "outline"];
        for (const key of keys) {
            if (obj[key] && typeof obj[key] === "string")
                root[key] = obj[key];
        }
    }

    FileView {
        path: root.themeFile
        watchChanges: true
        printErrors: false
        onLoaded: root.applyText(text())
        onFileChanged: reload()
    }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Paleta y rutas del greeter. La paleta y el fondo se sincronizan desde el
// escritorio con `wallpaper-theme` en /var/lib/qs-greeter (theme.json y
// background.jpg); si no existen se usan los valores de reserva.
Singleton {
    id: root

    readonly property string dataDir: Quickshell.env("QS_GREETER_DATA") || "/var/lib/qs-greeter"
    readonly property string themeFile: root.dataDir + "/theme.json"
    readonly property string backgroundFile: Quickshell.env("QS_GREETER_BG") || (root.dataDir + "/background.jpg")
    readonly property string backgroundSource: "file://" + root.backgroundFile

    property color bgDeep: "#09080d"
    property color bg: "#100c15"
    property color surface: "#16111d"
    property color surfaceAlt: "#201729"
    property color surfaceHigh: "#2c2039"
    property color surfaceTop: "#3a2949"
    property color fg: "#efeef1"
    property color fgDim: "#d6d2da"
    property color muted: "#a79eb3"
    property color faint: "#756586"
    property color accent: "#f03849"
    property color accentHover: "#f55967"
    property color accentPressed: "#f20f24"
    property color accentSoft: "#721d25"
    property color accentFg: "#110506"
    property color secondary: "#d9b38c"
    property color tertiary: "#86cb9f"
    property color success: "#95d69f"
    property color warning: "#e8d0a1"
    property color error: "#f0848e"
    property color info: "#a2c0dd"
    property color outline: "#645775"

    readonly property color line: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.07)
    readonly property color lineStrong: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.12)
    readonly property color border: root.line
    readonly property color borderStrong: root.lineStrong
    readonly property color hover: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.06)
    readonly property color field: Qt.rgba(root.bgDeep.r, root.bgDeep.g, root.bgDeep.b, 0.62)
    readonly property color card: Qt.rgba(root.surfaceAlt.r, root.surfaceAlt.g, root.surfaceAlt.b, 0.55)
    readonly property color panelTop: Qt.rgba(root.surfaceAlt.r, root.surfaceAlt.g, root.surfaceAlt.b, 0.975)
    readonly property color panelBottom: Qt.rgba(root.bg.r, root.bg.g, root.bg.b, 0.985)
    readonly property color accentSoftBg: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.12)
    readonly property color accentBorder: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.42)
    readonly property color errorBorder: Qt.rgba(root.error.r, root.error.g, root.error.b, 0.42)

    readonly property string fontSans: "Adwaita Sans"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    readonly property int radiusCard: 14
    readonly property int radiusTile: 8
    readonly property int radiusControl: 7
    readonly property int radiusChip: 6

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function applyText(raw) {
        let obj;
        try {
            obj = JSON.parse(String(raw || "{}"));
        } catch (e) {
            console.warn("[Greeter.Theme] theme.json inválido:", e);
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
        watchChanges: false
        printErrors: false
        onLoaded: root.applyText(text())
    }
}

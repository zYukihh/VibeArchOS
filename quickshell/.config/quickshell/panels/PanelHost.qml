import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services

// Ventana de paneles (una por monitor). Solo se muestra en el monitor destino
// cuando hay un panel abierto; el fondo (scrim) cierra al hacer clic y la
// ventana toma el teclado en exclusiva para Esc y campos de texto.
PanelWindow {
    id: host

    property var modelData: null
    screen: modelData

    readonly property string monitorName: {
        const hm = Hyprland.monitorFor(screen);
        return hm && hm.name ? String(hm.name) : String(screen?.name ?? "");
    }
    readonly property bool isOpen: ShellState.panel !== "" && ShellState.panelScreen === monitorName
    readonly property bool verticalCenter: ShellState.panel === "session"
    readonly property int topOffset: Theme.barHeight + Theme.barMargin * 2 + 10

    function panelFile(name) {
        switch (name) {
            case "control":
                return "ControlCenter.qml";
            case "notifications":
                return "NotificationsPanel.qml";
            case "media":
                return "MediaPanel.qml";
            case "calendar":
                return "CalendarPanel.qml";
            case "clipboard":
                return "ClipboardPanel.qml";
            case "session":
                return "SessionPanel.qml";
            case "settings":
                return "SettingsPanel.qml";
            case "switcher":
                return "SwitcherPanel.qml";
            case "wallpaper":
                return "WallpaperPanel.qml";
            case "notes":
                return "NotesPanel.qml";
            case "system":
                return "SystemPanel.qml";
            default:
                return "";
        }
    }

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    color: "transparent"
    visible: host.isOpen
    WlrLayershell.namespace: "quickshell-panel"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: host.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.exclusiveZone: 0

    onIsOpenChanged: {
        if (host.isOpen) {
            keyCatcher.forceActiveFocus();
            openAnim.restart();
        }
    }

    // Captura de teclado (Esc cierra) y foco inicial.
    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: event => {
            ShellState.closePanel();
            event.accepted = true;
        }
    }

    // Fondo transparente: el escritorio se ve normal (sin atenuar ni
    // desenfocar); solo se pinta la tarjeta del panel. Un clic fuera cierra.
    Item {
        id: scrim
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.closePanel()
        }
    }

    Flickable {
        id: flic
        width: loader.item ? loader.item.width : 0
        height: Math.min(loader.item ? loader.item.height : 0, host.height - flic.y - 16)
        x: Math.round((host.width - width) / 2)
        y: host.verticalCenter
            ? Math.max(24, Math.round((host.height - height) / 2))
            : host.topOffset
        contentWidth: width
        contentHeight: loader.item ? loader.item.height : 0
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: false

        Loader {
            id: loader
            opacity: 0
            scale: 0.985
            source: host.isOpen ? host.panelFile(ShellState.panel) : ""
            transformOrigin: Item.Top

            transform: Translate {
                id: panelSlide
                y: 0
            }

            onLoaded: {
                openAnim.restart();
                if (item && item.hasOwnProperty("initialFocus"))
                    item.initialFocus();
            }
        }
    }

    ParallelAnimation {
        id: openAnim
        NumberAnimation {
            target: loader
            property: "opacity"
            from: 0
            to: 1
            duration: 170
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: loader
            property: "scale"
            from: 0.94
            to: 1
            duration: 220
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: panelSlide
            property: "y"
            from: 16
            to: 0
            duration: 230
            easing.type: Easing.OutCubic
        }
    }
}

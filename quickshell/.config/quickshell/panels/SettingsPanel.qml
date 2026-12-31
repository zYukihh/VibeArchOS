import QtQuick
import Quickshell
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 452
    spacing: 10

    component SectionTitle: Text {
        text: ""
        font.family: Theme.fontMono
        font.pixelSize: 9
        font.weight: Font.DemiBold
        font.letterSpacing: 1.2
        color: Theme.faint
    }

    component Swatch: Rectangle {
        width: 20
        height: 20
        radius: Theme.radiusChip
        border.width: 1
        border.color: Theme.lineStrong
    }

    component Shortcut: Item {
        id: sc
        property string keys: ""
        property string desc: ""
        width: (card.width - card.padding * 2 - 6) / 2
        height: 20

        Row {
            anchors.fill: parent
            spacing: 5
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: 102
                text: sc.keys
                elide: Text.ElideRight
                font.family: Theme.fontMono
                font.pixelSize: 8
                color: Theme.accent
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 107
                text: sc.desc
                elide: Text.ElideRight
                font.family: Theme.fontSans
                font.pixelSize: 10
                color: Theme.fgDim
            }
        }
    }

    component ActionTile: Rectangle {
        id: tile
        property string glyph: ""
        property string label: ""
        signal clicked()
        width: (card.width - card.padding * 2 - 6) / 2
        height: 32
        radius: Theme.radiusControl
        color: tileMouse.containsMouse ? Theme.hoverStrong : Theme.card
        border.width: 1
        border.color: tileMouse.containsMouse ? Theme.lineStrong : Theme.line

        Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tile.glyph
                font.family: Theme.fontMono
                font.pixelSize: 11
                color: tileMouse.containsMouse ? Theme.accent : Theme.muted
                Behavior on color { ColorAnimation { duration: Theme.motionFast } }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tile.label
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Theme.fgDim
            }
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }

    component Divider: Rectangle {
        width: parent.width
        height: 1
        color: Theme.line
    }

    component SettingToggle: Item {
        id: row
        property string label: ""
        property bool checked: false
        signal toggled(bool value)
        width: parent ? parent.width : 0
        height: 32

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: row.label
            font.family: Theme.fontSans
            font.pixelSize: 12
            color: Theme.fgDim
        }
        ToggleSwitch {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: row.checked
            onToggled: value => row.toggled(value)
        }
    }

    // Cabecera
    Item {
        width: parent.width
        height: 24

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Ajustes del shell")
            font.family: Theme.fontSans
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Theme.fg
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("QUICKSHELL")
            font.family: Theme.fontMono
            font.pixelSize: 8
            font.letterSpacing: 1.0
            color: Theme.faint
        }
    }

    // -------------------------------- APARIENCIA -------------------------------
    SectionTitle { text: I18n.t("APARIENCIA") }

    Rectangle {
        width: parent.width
        height: 52
        radius: Theme.radiusTile
        color: Theme.card
        border.width: 1
        border.color: Theme.line

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 11
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Swatch { color: Theme.bg }
            Swatch { color: Theme.surfaceAlt }
            Swatch { color: Theme.accent }
            Swatch { color: Theme.secondary }
            Swatch { color: Theme.fg }
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 145
            anchors.right: parent.right
            anchors.rightMargin: 11
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                text: I18n.t("Paleta del fondo")
                elide: Text.ElideRight
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Theme.fg
            }
            Text {
                width: parent.width
                text: "wallpaper-theme · " + String(Theme.accent).toUpperCase()
                elide: Text.ElideRight
                font.family: Theme.fontMono
                font.pixelSize: 8
                color: Theme.faint
            }
        }
    }

    Row {
        width: parent.width
        spacing: 6

        TextButton {
            width: (parent.width - 6) / 2
            outlined: true
            glyph: Icons.refresh
            label: I18n.t("Regenerar tema")
            onClicked: Quickshell.execDetached([Theme.home + "/.local/bin/wallpaper-theme"])
        }
        TextButton {
            width: (parent.width - 6) / 2
            outlined: true
            glyph: Icons.image
            label: I18n.t("Elegir fondo…")
            onClicked: {
                ShellState.closePanel();
                Quickshell.execDetached([Theme.home + "/.local/bin/wallpaper-select"]);
            }
        }
    }

    SettingToggle {
        label: I18n.t("Mostrar barra")
        checked: !ShellState.barHidden
        onToggled: value => {
            if (value === ShellState.barHidden)
                ShellState.setBarHidden(!value);
        }
    }

    SettingToggle {
        label: I18n.t("No molestar")
        checked: Notifications.dnd
        onToggled: value => {
            if (value !== Notifications.dnd)
                Notifications.toggleDnd();
        }
    }

    Divider {}

    // ---------------------------------- SISTEMA --------------------------------
    SectionTitle { text: I18n.t("SISTEMA") }

    Row {
        width: parent.width
        spacing: 6
        ActionTile {
            glyph: Icons.wifi
            label: I18n.t("Redes")
            onClicked: Quickshell.execDetached(["nm-connection-editor"])
        }
        ActionTile {
            glyph: Icons.bluetooth
            label: I18n.t("Bluetooth")
            onClicked: Quickshell.execDetached(["blueman-manager"])
        }
    }
    Row {
        width: parent.width
        spacing: 6
        ActionTile {
            glyph: Icons.volumeUp
            label: I18n.t("Audio")
            onClicked: Quickshell.execDetached(["pavucontrol"])
        }
        ActionTile {
            glyph: Icons.clipboard
            label: I18n.t("Portapapeles")
            onClicked: ShellState.openPanel("clipboard", "")
        }
    }
    Row {
        width: parent.width
        spacing: 6
        ActionTile {
            glyph: Icons.cpu
            label: I18n.t("Monitor")
            onClicked: ShellState.openPanel("system", "")
        }
        ActionTile {
            glyph: Icons.wallpaper
            label: I18n.t("Fondos")
            onClicked: ShellState.openPanel("wallpaper", "")
        }
    }

    Divider {}

    // ---------------------------------- ATAJOS ---------------------------------
    SectionTitle { text: I18n.t("ATAJOS") }

    Grid {
        width: parent.width
        columns: 2
        rowSpacing: 1
        columnSpacing: 4

        Shortcut { keys: "Super"; desc: I18n.t("Lanzador (Fuzzel)") }
        Shortcut { keys: "Super+R"; desc: I18n.t("Centro de control") }
        Shortcut { keys: "Super+M"; desc: I18n.t("Reproductor") }
        Shortcut { keys: "Super+Shift+M"; desc: I18n.t("Monitor del sistema") }
        Shortcut { keys: "Super+V"; desc: I18n.t("Portapapeles") }
        Shortcut { keys: "Super+Shift+N"; desc: I18n.t("Notas") }
        Shortcut { keys: "Super+Period"; desc: "Emojis" }
        Shortcut { keys: "Super+Z"; desc: I18n.t("Ajustes") }
        Shortcut { keys: "Super+Shift+Tab"; desc: I18n.t("Ventanas") }
        Shortcut { keys: "Super+B"; desc: I18n.t("Recargar el shell") }
        Shortcut { keys: "Super+Alt+Backspace"; desc: I18n.t("Mostrar/ocultar barra") }
        Shortcut { keys: "Super+Esc"; desc: I18n.t("Bloquear pantalla") }
        Shortcut { keys: "Super+Shift+S"; desc: I18n.t("Captura completa") }
        Shortcut { keys: "Super+Ctrl+Shift+S"; desc: I18n.t("Captura de área") }
        Shortcut { keys: "Super+Shift+P"; desc: I18n.t("Selector de color") }
        Shortcut { keys: "Super+W"; desc: I18n.t("Selector de fondos") }
        Shortcut { keys: "Super+Shift+R"; desc: I18n.t("Grabar pantalla") }
    }
}

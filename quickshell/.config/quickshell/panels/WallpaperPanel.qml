import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.components

// Selector de fondos estilo ArchEclipse: miniaturas por categoría, se aplica
// al monitor donde está abierto el panel y se regenera la paleta del tema.
PanelCard {
    id: card
    implicitWidth: 760
    spacing: 10

    property string selectedCategory: ""

    readonly property var cats: Wallpapers.categories || []
    readonly property var currentCat: {
        for (const c of card.cats) {
            if (c && c.name === card.selectedCategory)
                return c;
        }
        return card.cats.length > 0 ? card.cats[0] : null;
    }
    readonly property var items: card.currentCat && card.currentCat.items ? card.currentCat.items : []
    readonly property string targetMonitor: ShellState.panelScreen !== "" ? ShellState.panelScreen : (Wallpapers.focused || ShellState.focusedMonitorName)
    readonly property real tileW: Math.floor((card.width - card.padding * 2 - 20) / 3)
    readonly property real tileH: Math.round(card.tileW * 9 / 16) + 34

    function initialFocus() {
        Wallpapers.refresh(true);
    }

    Component.onCompleted: Wallpapers.refresh(true)

    Connections {
        target: Wallpapers
        function onCategoriesChanged() {
            const names = (Wallpapers.categories || []).map(c => c.name);
            if (names.length > 0 && names.indexOf(card.selectedCategory) < 0)
                card.selectedCategory = names[0];
        }
    }

    // Diálogo para añadir fondos (copia a custom/)
    Process {
        id: addProc
        command: ["bash", "-c", 'mkdir -p "$HOME/.config/wallpapers/custom"; files=$(zenity --file-selection --multiple --separator="\\n" --title="' + I18n.t("Elegir fondo(s)") + '" --file-filter="' + I18n.t("Fondos | *.mp4 *.webm *.mkv *.mov *.jpg *.jpeg *.png *.webp *.gif *.bmp *.avif") + '" 2>/dev/null) || exit 0; [ -n "$files" ] || exit 0; while IFS= read -r f; do [ -f "$f" ] && cp -n -- "$f" "$HOME/.config/wallpapers/custom/"; done <<< "$files"']
        onExited: {
            Wallpapers.refresh(true);
        }
    }

    // --------------------------------- CABECERA --------------------------------
    Item {
        width: parent.width
        height: 34

        Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                text: I18n.t("Fondos de pantalla")
                font.family: Theme.fontSans
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.fg
            }
            Text {
                text: {
                    const n = Wallpapers.countOf(card.cats);
                    const base = I18n.t(n === 1 ? "%1 fondo" : "%1 fondos", n)
                        + I18n.t(" · monitor %1", card.targetMonitor !== "" ? card.targetMonitor : "—");
                    return Wallpapers.applying ? base + I18n.t(" · aplicando y generando paleta…") : base;
                }
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.letterSpacing: 0.7
                color: Wallpapers.applying ? Theme.accent : Theme.faint
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            TextButton {
                compact: true
                outlined: true
                glyph: Icons.shuffle
                label: I18n.t("Aleatorio")
                enabled: card.items.length > 0 && !Wallpapers.applying
                onClicked: Wallpapers.applyRandom(card.selectedCategory, card.targetMonitor)
            }
            TextButton {
                compact: true
                outlined: true
                glyph: Icons.plus
                label: I18n.t("Añadir…")
                onClicked: addProc.running = true
            }
            IconButton {
                glyph: Icons.folder
                size: 28
                iconSize: 12
                tint: Theme.muted
                onClicked: Quickshell.execDetached(["xdg-open", Theme.home + "/.config/wallpapers/custom"])
            }
            IconButton {
                glyph: Icons.refresh
                size: 28
                iconSize: 12
                tint: Theme.muted
                onClicked: Wallpapers.refresh(true)
            }
        }
    }

    // ------------------------------- CATEGORÍAS --------------------------------
    Flow {
        visible: card.cats.length > 0
        width: parent.width
        spacing: 6

        Repeater {
            model: card.cats

            delegate: TextButton {
                required property var modelData
                compact: true
                outlined: true
                active: card.selectedCategory === modelData.name || (card.selectedCategory === "" && card.cats.length > 0 && card.cats[0].name === modelData.name)
                label: String(modelData.name) + "  ·  " + (modelData.items ? modelData.items.length : 0)
                onClicked: card.selectedCategory = modelData.name
            }
        }
    }

    // --------------------------------- ESTADO ----------------------------------
    Item {
        visible: Wallpapers.loading && card.items.length === 0
        width: parent.width
        height: 150

        Column {
            anchors.centerIn: parent
            spacing: 10
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Icons.image
                font.family: Theme.fontMono
                font.pixelSize: 30
                color: Theme.alpha(Theme.fg, 0.3)
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("Buscando fondos y generando miniaturas…")
                font.family: Theme.fontSans
                font.pixelSize: 12
                color: Theme.muted
            }
        }
    }

    Item {
        visible: !Wallpapers.loading && card.items.length === 0
        width: parent.width
        height: 170

        Column {
            anchors.centerIn: parent
            spacing: 10
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Icons.image
                font.family: Theme.fontMono
                font.pixelSize: 32
                color: Theme.alpha(Theme.fg, 0.25)
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("No hay fondos en esta categoría")
                font.family: Theme.fontSans
                font.pixelSize: 13
                color: Theme.muted
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("Usa «Añadir…» o copia vídeos/imágenes a ~/.config/wallpapers/custom")
                font.family: Theme.fontSans
                font.pixelSize: 11
                color: Theme.alpha(Theme.muted, 0.85)
            }
        }
    }

    // --------------------------------- REJILLA ---------------------------------
    Flickable {
        id: flick
        visible: card.items.length > 0
        width: parent.width
        height: Math.min(contentHeight, 540)
        contentWidth: width
        contentHeight: grid.implicitHeight
        clip: true
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds

        Grid {
            id: grid
            width: flick.width
            columns: 3
            spacing: 10

            Repeater {
                model: card.items

                delegate: Rectangle {
                    id: tile
                    required property var modelData
                    readonly property bool isActive: Wallpapers.isActive(tile.modelData, card.targetMonitor)
                    readonly property bool hasThumb: String(tile.modelData.thumb || "") !== ""
                    readonly property string thumbSource: {
                        if (tile.modelData.video || tile.modelData.gif) {
                            return tile.hasThumb ? "file://" + tile.modelData.thumb : "";
                        }
                        return "file://" + tile.modelData.path;
                    }

                    width: card.tileW
                    height: card.tileH
                    radius: Theme.radiusTile
                    color: Theme.card
                    border.width: 1
                    border.color: tile.isActive ? Theme.accent : (tileMouse.containsMouse ? Theme.lineStrong : Theme.line)

                    Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }
                    scale: tileMouse.pressed ? 0.985 : 1.0
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    // Miniatura
                    Rectangle {
                        id: thumbBox
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 1
                        height: tile.height - 30
                        radius: 7
                        color: Theme.bgDeep
                        clip: true

                        Image {
                            id: thumb
                            anchors.fill: parent
                            source: tile.thumbSource
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                            opacity: status === Image.Ready ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: thumb.status !== Image.Ready
                            text: tile.modelData.video ? Icons.playCircle : Icons.image
                            font.family: Theme.fontMono
                            font.pixelSize: 26
                            color: Theme.alpha(Theme.fg, 0.35)
                        }

                        // Degradado inferior para el nombre
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 34
                            color: "transparent"
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "transparent" }
                                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.55) }
                            }
                        }

                        // Hover: aplicar
                        Rectangle {
                            anchors.fill: parent
                            color: Qt.rgba(0, 0, 0, 0.35)
                            opacity: tileMouse.containsMouse && !tile.isActive ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 120 } }

                            Rectangle {
                                anchors.centerIn: parent
                                width: applyLabel.implicitWidth + 22
                                height: 26
                                radius: Theme.radiusControl
                                color: Theme.accent

                                Text {
                                    id: applyLabel
                                    anchors.centerIn: parent
                                    text: Wallpapers.applying ? I18n.t("Aplicando…") : I18n.t("Aplicar fondo")
                                    font.family: Theme.fontSans
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    color: Theme.accentFg
                                }
                            }
                        }

                        // Insignia de vídeo
                        Rectangle {
                            visible: tile.modelData.video || tile.modelData.gif
                            anchors.left: parent.left
                            anchors.leftMargin: 7
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 7
                            width: 20
                            height: 20
                            radius: Theme.radiusChip
                            color: Qt.rgba(0, 0, 0, 0.55)

                            Text {
                                anchors.centerIn: parent
                                text: tile.modelData.video ? Icons.play : Icons.music
                                font.family: Theme.fontMono
                                font.pixelSize: 8
                                color: "#ffffff"
                            }
                        }

                        // Insignia de activo
                        Rectangle {
                            visible: tile.isActive
                            anchors.right: parent.right
                            anchors.rightMargin: 7
                            anchors.top: parent.top
                            anchors.topMargin: 7
                            width: 20
                            height: 20
                            radius: Theme.radiusChip
                            color: Theme.accent

                            Text {
                                anchors.centerIn: parent
                                text: Icons.check
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                color: Theme.accentFg
                            }
                        }
                    }

                    // Nombre
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 9
                        anchors.right: parent.right
                        anchors.rightMargin: 9
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 6
                        height: 16
                        text: String(tile.modelData.name || "")
                        elide: Text.ElideMiddle
                        verticalAlignment: Text.AlignVCenter
                        font.family: Theme.fontSans
                        font.pixelSize: 10
                        font.weight: tile.isActive ? Font.DemiBold : Font.Normal
                        color: tile.isActive ? Theme.accent : Theme.fgDim
                    }

                    MouseArea {
                        id: tileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Wallpapers.applyItem(tile.modelData, card.targetMonitor)
                    }
                }
            }
        }
    }

    // --------------------------------- PIE -------------------------------------
    Row {
        width: parent.width
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - legend.width - 8
            text: Wallpapers.error !== ""
                ? Wallpapers.error
                : I18n.t("Clic en una miniatura para aplicarla a %1 y regenerar la paleta",
                    card.targetMonitor !== "" ? card.targetMonitor : I18n.t("el monitor actual"))
            elide: Text.ElideRight
            font.family: Theme.fontSans
            font.pixelSize: 10
            color: Wallpapers.error !== "" ? Theme.error : Theme.faint
        }

        Text {
            id: legend
            anchors.verticalCenter: parent.verticalCenter
            text: Wallpapers.paletteOutput !== "" ? I18n.t("PALETA · ") + Wallpapers.paletteOutput : ""
            font.family: Theme.fontMono
            font.pixelSize: 8
            font.letterSpacing: 0.7
            color: Theme.faint
        }
    }
}

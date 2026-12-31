import QtQuick
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 432
    spacing: 10

    property string query: ""
    readonly property var filtered: {
        const q = card.query.trim().toLowerCase();
        const list = Clipboard.entries || [];
        if (q === "")
            return list;
        return list.filter(e => e && e.type === "text" && String(e.text || "").toLowerCase().indexOf(q) >= 0);
    }

    function initialFocus() {
        searchInput.forceActiveFocus();
    }

    // Cabecera
    Item {
        width: parent.width
        height: 24

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Portapapeles")
            font.family: Theme.fontSans
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Theme.fg
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("%1 elementos", Clipboard.entries.length).toUpperCase()
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.letterSpacing: 0.9
                color: Theme.faint
            }

            TextButton {
                compact: true
                outlined: true
                danger: true
                glyph: Icons.trash
                label: I18n.t("Limpiar")
                enabled: Clipboard.entries.length > 0
                onClicked: Clipboard.clearHistory()
            }
        }
    }

    // Buscador
    Rectangle {
        width: parent.width
        height: 34
        radius: Theme.radiusControl
        color: Theme.field
        border.width: 1
        border.color: searchInput.activeFocus ? Theme.accentBorder : Theme.line

        Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

        Text {
            id: searchGlyph
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.search
            font.family: Theme.fontMono
            font.pixelSize: 10
            color: Theme.faint
        }

        TextInput {
            id: searchInput
            anchors.left: searchGlyph.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.fg
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentFg
            font.family: Theme.fontSans
            font.pixelSize: 12
            clip: true
            onTextChanged: card.query = text

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: searchInput.text === ""
                text: I18n.t("Buscar en el historial…")
                font.family: Theme.fontSans
                font.pixelSize: 12
                color: Theme.faint
            }
        }
    }

    // Vacío
    Item {
        visible: card.filtered.length === 0
        width: parent.width
        height: 116

        Column {
            anchors.centerIn: parent
            spacing: 9

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 40
                height: 40
                radius: Theme.radiusTile
                color: Theme.card
                border.width: 1
                border.color: Theme.line

                Text {
                    anchors.centerIn: parent
                    text: Icons.clipboard
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                    color: Theme.faint
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: card.query !== "" ? I18n.t("Sin resultados") : I18n.t("Historial vacío")
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Theme.fgDim
            }
        }
    }

    // Lista
    Flickable {
        id: flick
        visible: card.filtered.length > 0
        width: parent.width
        height: Math.min(contentHeight, 420)
        contentWidth: width
        contentHeight: listCol.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: listCol
            width: flick.width
            spacing: 4

            Repeater {
                model: card.filtered

                delegate: Rectangle {
                    id: entryRow
                    required property var modelData
                    readonly property bool isImage: entryRow.modelData.type === "image"
                    width: listCol.width
                    height: entryRow.isImage ? 72 : Math.max(40, bodyText.implicitHeight + 22)
                    radius: Theme.radiusControl
                    color: entryMouse.containsMouse ? Theme.hoverStrong : Theme.card
                    border.width: 1
                    border.color: entryMouse.containsMouse ? Theme.lineStrong : Theme.line

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                    Rectangle {
                        id: leading
                        anchors.left: parent.left
                        anchors.leftMargin: 7
                        anchors.verticalCenter: parent.verticalCenter
                        width: entryRow.isImage ? 56 : 24
                        height: entryRow.isImage ? 56 : 24
                        radius: Theme.radiusChip
                        color: Theme.accentSoftBg
                        clip: true

                        Image {
                            visible: entryRow.isImage
                            anchors.fill: parent
                            source: entryRow.isImage && entryRow.modelData.path ? "file://" + entryRow.modelData.path : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !entryRow.isImage
                            text: entryRow.modelData.type === "image" ? Icons.image : Icons.clipboard
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            color: Theme.accent
                        }
                    }

                    Column {
                        id: bodyCol
                        anchors.left: leading.right
                        anchors.leftMargin: 10
                        anchors.right: meta.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Text {
                            id: bodyText
                            width: parent.width
                            visible: !entryRow.isImage
                            text: String(entryRow.modelData.text || "")
                            color: Theme.fgDim
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            visible: entryRow.isImage
                            text: I18n.t("Imagen · ") + String(entryRow.modelData.mime || "image/png")
                            color: Theme.fgDim
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }

                        Text {
                            width: parent.width
                            text: Clipboard.timeFor(entryRow.modelData.ts)
                            color: Theme.faint
                            font.family: Theme.fontMono
                            font.pixelSize: 8
                        }
                    }

                    Item {
                        id: meta
                        z: 2
                        anchors.right: parent.right
                        anchors.rightMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: 24

                        IconButton {
                            anchors.centerIn: parent
                            glyph: Icons.trash
                            size: 24
                            iconSize: 10
                            tint: Theme.faint
                            onClicked: Clipboard.removeEntry(entryRow.modelData.ts)
                        }
                    }

                    MouseArea {
                        id: entryMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Clipboard.copyEntry(entryRow.modelData)
                    }
                }
            }
        }
    }
}

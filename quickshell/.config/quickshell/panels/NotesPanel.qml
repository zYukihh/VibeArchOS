import QtQuick
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 432
    spacing: 9

    property int editingId: -1
    property string draft: ""

    function initialFocus() {
        input.forceActiveFocus();
    }

    function commit() {
        const text = input.text.trim();
        if (text === "")
            return;
        if (card.editingId > 0)
            Notes.update(card.editingId, text);
        else
            Notes.add(text);
        input.text = "";
        card.editingId = -1;
        card.draft = "";
    }

    function startEdit(note) {
        if (!note)
            return;
        card.editingId = note.id;
        input.text = note.text || "";
        input.cursorPosition = input.text.length;
        input.forceActiveFocus();
    }

    function cancelEdit() {
        card.editingId = -1;
        input.text = "";
        input.forceActiveFocus();
    }

    // Cabecera
    Item {
        width: parent.width
        height: 24

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Notas")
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
                text: I18n.t(Notes.notes.length === 1 ? "%1 nota" : "%1 notas", Notes.notes.length).toUpperCase()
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
                label: I18n.t("Vaciar")
                enabled: Notes.notes.length > 0
                onClicked: Notes.clearAll()
            }
        }
    }

    // Nueva nota / edición
    Row {
        width: parent.width
        spacing: 6
        height: 34

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - addBtn.width - 6
            height: 34
            radius: Theme.radiusControl
            color: Theme.field
            border.width: 1
            border.color: input.activeFocus ? Theme.accentBorder : Theme.line

            Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

            TextInput {
                id: input
                anchors.fill: parent
                anchors.leftMargin: 11
                anchors.rightMargin: 11
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.fg
                selectionColor: Theme.accent
                selectedTextColor: Theme.accentFg
                font.family: Theme.fontSans
                font.pixelSize: 12
                clip: true
                onTextChanged: card.draft = text
                onAccepted: card.commit()
                Keys.onEscapePressed: event => {
                    if (card.editingId >= 0) {
                        card.cancelEdit();
                    } else {
                        card.draft = "";
                        input.text = "";
                    }
                    event.accepted = true;
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text === ""
                    text: card.editingId > 0 ? I18n.t("Editar nota…") : I18n.t("Escribe una nota y pulsa Intro…")
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    color: Theme.faint
                }
            }
        }

        TextButton {
            id: addBtn
            anchors.verticalCenter: parent.verticalCenter
            active: true
            glyph: card.editingId > 0 ? Icons.save : Icons.plus
            label: card.editingId > 0 ? I18n.t("Guardar") : I18n.t("Añadir")
            enabled: card.draft.trim() !== ""
            onClicked: card.commit()
        }
    }

    Text {
        visible: card.editingId > 0
        width: parent.width
        text: I18n.t("Editando nota #%1 · Esc para cancelar", card.editingId)
        font.family: Theme.fontMono
        font.pixelSize: 8
        color: Theme.accent
    }

    // Vacío
    Item {
        visible: Notes.notes.length === 0
        width: parent.width
        height: 112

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
                    text: Icons.note
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                    color: Theme.faint
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("Sin notas guardadas")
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
        visible: Notes.notes.length > 0
        width: parent.width
        height: Math.min(contentHeight, 400)
        contentWidth: width
        contentHeight: notesCol.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: notesCol
            width: flick.width
            spacing: 5

            Repeater {
                model: Notes.notes

                delegate: Rectangle {
                    id: noteRow
                    required property var modelData
                    readonly property bool editing: card.editingId === noteRow.modelData.id
                    width: notesCol.width
                    height: Math.max(42, noteText.implicitHeight + 24)
                    radius: Theme.radiusControl
                    color: noteRow.editing ? Theme.accentSoftBg : Theme.card
                    border.width: 1
                    border.color: noteRow.editing ? Theme.accentBorder : Theme.line

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Notes.copyNote(noteRow.modelData);
                            ShellState.closePanel();
                        }
                    }

                    Text {
                        id: noteText
                        anchors.left: parent.left
                        anchors.leftMargin: 11
                        anchors.right: actions.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(noteRow.modelData.text || "")
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgDim
                    }

                    Row {
                        id: actions
                        z: 2
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0

                        IconButton {
                            glyph: Icons.copy
                            size: 24
                            iconSize: 10
                            tint: Theme.faint
                            onClicked: Notes.copyNote(noteRow.modelData)
                        }
                        IconButton {
                            glyph: Icons.pencil
                            size: 24
                            iconSize: 10
                            tint: Theme.faint
                            onClicked: card.startEdit(noteRow.modelData)
                        }
                        IconButton {
                            glyph: Icons.trash
                            size: 24
                            iconSize: 10
                            tint: Theme.faint
                            onClicked: {
                                if (card.editingId === noteRow.modelData.id) {
                                    card.editingId = -1;
                                    input.text = "";
                                }
                                Notes.remove(noteRow.modelData.id);
                            }
                        }
                    }
                }
            }
        }
    }

    Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: I18n.t("CLIC EN UNA NOTA PARA COPIARLA")
        font.family: Theme.fontMono
        font.pixelSize: 8
        font.letterSpacing: 0.9
        color: Theme.faint
    }
}

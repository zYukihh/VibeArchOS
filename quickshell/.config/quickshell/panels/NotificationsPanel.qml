import QtQuick
import Quickshell.Services.Notifications
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 392
    spacing: 10

    readonly property var items: Notifications.history || []

    function timeLabel(ms) {
        const d = new Date(Number(ms) || 0);
        if (isNaN(d.getTime()))
            return "";
        const now = new Date();
        if (d.toDateString() === now.toDateString())
            return Qt.formatDateTime(d, "HH:mm");
        return Qt.formatDateTime(d, "dd/MM HH:mm");
    }

    // Cabecera
    Item {
        width: parent.width
        height: 26

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Notificaciones")
            font.family: Theme.fontSans
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Theme.fg
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            TextButton {
                compact: true
                outlined: true
                active: Notifications.dnd
                glyph: Notifications.dnd ? Icons.bellOff : Icons.bell
                label: I18n.t("No molestar")
                onClicked: Notifications.toggleDnd()
            }
            TextButton {
                compact: true
                outlined: true
                danger: true
                glyph: Icons.trash
                label: I18n.t("Limpiar")
                enabled: card.items.length > 0
                onClicked: Notifications.clearHistory()
            }
        }
    }

    // Vacío
    Item {
        visible: card.items.length === 0
        width: parent.width
        height: 128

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
                    text: Notifications.dnd ? Icons.bellOff : Icons.bell
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                    color: Theme.faint
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Notifications.dnd ? I18n.t("No molestar está activado") : I18n.t("Sin notificaciones")
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Theme.fgDim
            }
        }
    }

    // Historial
    Flickable {
        id: flick
        visible: card.items.length > 0
        width: parent.width
        height: Math.min(contentHeight, 440)
        contentWidth: width
        contentHeight: histCol.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: histCol
            width: flick.width
            spacing: 6

            Repeater {
                model: card.items

                delegate: Rectangle {
                    id: notifCard
                    required property var modelData
                    readonly property bool critical: String(modelData.urgency) === String(NotificationUrgency.Critical)
                    readonly property bool hasIcon: String(modelData.iconSource || "") !== ""
                    readonly property var actions: modelData.actions || []
                    width: histCol.width
                    height: contentCol.implicitHeight + 22
                    radius: Theme.radiusTile
                    color: Theme.card
                    border.width: 1
                    border.color: notifCard.critical ? Theme.errorBorder : Theme.line

                    // Rail de acento / urgencia
                    Rectangle {
                        x: 0
                        y: 9
                        width: 2
                        height: Math.max(8, parent.height - 18)
                        radius: 1
                        color: notifCard.critical ? Theme.error : Theme.alpha(Theme.accent, 0.85)
                    }

                    // Icono de la app
                    Rectangle {
                        id: iconBox
                        anchors.left: parent.left
                        anchors.leftMargin: 13
                        anchors.top: parent.top
                        anchors.topMargin: 11
                        width: 28
                        height: 28
                        radius: Theme.radiusChip
                        color: notifCard.critical ? Theme.errorSoft : Theme.accentSoftBg
                        clip: true

                        Image {
                            visible: notifCard.hasIcon
                            anchors.fill: parent
                            anchors.margins: 5
                            source: notifCard.hasIcon ? notifCard.modelData.iconSource : ""
                            sourceSize.width: 36
                            sourceSize.height: 36
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: false
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !notifCard.hasIcon
                            text: notifCard.critical ? Icons.warning : Icons.bell
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            color: notifCard.critical ? Theme.error : Theme.accent
                        }
                    }

                    // Contenido
                    Column {
                        id: contentCol
                        anchors.left: iconBox.right
                        anchors.leftMargin: 10
                        anchors.right: closeBtn.left
                        anchors.rightMargin: 6
                        anchors.top: parent.top
                        anchors.topMargin: 11
                        spacing: 3

                        Item {
                            width: parent.width
                            height: 14

                            Text {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - timeText.width - 8
                                text: String(notifCard.modelData.appName || "").toUpperCase()
                                elide: Text.ElideRight
                                font.family: Theme.fontMono
                                font.pixelSize: 8
                                font.weight: Font.DemiBold
                                font.letterSpacing: 0.8
                                color: Theme.muted
                            }
                            Text {
                                id: timeText
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: card.timeLabel(notifCard.modelData.time)
                                font.family: Theme.fontMono
                                font.pixelSize: 8
                                color: Theme.faint
                            }
                        }

                        Text {
                            width: parent.width
                            text: String(notifCard.modelData.summary || "")
                            wrapMode: Text.Wrap
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: Theme.fg
                        }

                        Text {
                            visible: String(notifCard.modelData.body || "") !== ""
                            width: parent.width
                            text: String(notifCard.modelData.body || "")
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                            font.family: Theme.fontSans
                            font.pixelSize: 10
                            color: Theme.fgDim
                        }

                        Row {
                            visible: notifCard.actions.length > 0
                            spacing: 5
                            height: visible ? 24 : 0

                            Repeater {
                                model: notifCard.actions

                                delegate: TextButton {
                                    required property var modelData
                                    compact: true
                                    outlined: true
                                    label: String(modelData.text || I18n.t("Acción"))
                                    onClicked: {
                                        Notifications.invokeAction(notifCard.modelData.id, modelData.identifier);
                                        Notifications.dismissHistory(notifCard.modelData.id);
                                    }
                                }
                            }
                        }
                    }

                    // Cerrar
                    IconButton {
                        id: closeBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 5
                        anchors.top: parent.top
                        anchors.topMargin: 5
                        glyph: Icons.close
                        size: 22
                        iconSize: 8
                        tint: Theme.faint
                        onClicked: Notifications.dismissHistory(notifCard.modelData.id)
                    }
                }
            }
        }
    }
}

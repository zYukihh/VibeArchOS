import QtQuick
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 372
    spacing: 12

    readonly property var player: Media.player
    property int tick: 0
    readonly property real position: {
        card.tick;
        return card.player ? Number(card.player.position) || 0 : 0;
    }
    readonly property real length: card.player ? Number(card.player.length) || 0 : 0
    readonly property real ratio: card.length > 0 ? Math.max(0, Math.min(1, card.position / card.length)) : 0

    Timer {
        interval: 1000
        repeat: true
        running: card.visible && Media.playing
        onTriggered: card.tick++
    }

    function fmt(sec) {
        const total = Math.max(0, Math.floor(Number(sec) || 0));
        const m = Math.floor(total / 60);
        const s = total % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    function seekRatio(r) {
        const p = card.player;
        if (!p || card.length <= 0)
            return;
        try {
            if (p.canSeek === false)
                return;
            p.seek(r * card.length - card.position);
        } catch (e) {}
    }

    // Cabecera
    Item {
        width: parent.width
        height: 22

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Reproductor")
            font.family: Theme.fontSans
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Theme.fg
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: Media.hasPlayer ? String(Media.identity).toUpperCase() : ""
            font.family: Theme.fontMono
            font.pixelSize: 8
            font.letterSpacing: 0.9
            color: Theme.faint
        }
    }

    // Sin reproductor
    Item {
        visible: !Media.hasPlayer
        width: parent.width
        height: 188

        Column {
            anchors.centerIn: parent
            spacing: 12

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 48
                height: 48
                radius: Theme.radiusTile
                color: Theme.card
                border.width: 1
                border.color: Theme.line

                Text {
                    anchors.centerIn: parent
                    text: Icons.music
                    font.family: Theme.fontMono
                    font.pixelSize: 18
                    color: Theme.faint
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("Sin reproducción")
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Theme.fgDim
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("Compatible con cualquier reproductor MPRIS")
                font.family: Theme.fontSans
                font.pixelSize: 10
                color: Theme.faint
            }
        }
    }

    // Portada + metadatos
    Row {
        visible: Media.hasPlayer
        width: parent.width
        spacing: 14

        Rectangle {
            width: 104
            height: 104
            radius: Theme.radiusTile
            color: Theme.card
            border.width: 1
            border.color: Theme.line
            clip: true

            Image {
                id: art
                anchors.fill: parent
                anchors.margins: 1
                source: Media.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                visible: status === Image.Ready
            }

            Text {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: Icons.music
                font.family: Theme.fontMono
                font.pixelSize: 26
                color: Theme.faint
            }
        }

        Column {
            width: parent.width - 104 - 14
            height: 104
            spacing: 3

            Text {
                text: Media.playing ? I18n.t("REPRODUCIENDO") : I18n.t("EN PAUSA")
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.weight: Font.DemiBold
                font.letterSpacing: 1.1
                color: Media.playing ? Theme.accent : Theme.faint
            }
            Text {
                width: parent.width
                text: Media.title !== "" ? Media.title : I18n.t("Sin título")
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.Wrap
                font.family: Theme.fontSans
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.fg
            }
            Text {
                width: parent.width
                text: Media.artist
                elide: Text.ElideRight
                font.family: Theme.fontSans
                font.pixelSize: 12
                color: Theme.fgDim
            }
            Text {
                width: parent.width
                text: Media.album
                visible: text !== ""
                elide: Text.ElideRight
                font.family: Theme.fontSans
                font.pixelSize: 10
                color: Theme.faint
            }
        }
    }

    // Progreso
    Item {
        visible: Media.hasPlayer
        width: parent.width
        height: 26

        Rectangle {
            id: track
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 4
            height: 4
            radius: 2
            color: Theme.track

            Rectangle {
                width: parent.width * card.ratio
                height: parent.height
                radius: 2
                color: Theme.accent
            }

            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -6
                anchors.bottomMargin: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: event => card.seekRatio(Math.max(0, Math.min(1, event.x / width)))
            }
        }

        Text {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            text: card.fmt(card.position)
            font.family: Theme.fontMono
            font.pixelSize: 8
            color: Theme.faint
        }
        Text {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            text: card.fmt(card.length)
            font.family: Theme.fontMono
            font.pixelSize: 8
            color: Theme.faint
        }
    }

    // Controles
    Item {
        visible: Media.hasPlayer
        width: parent.width
        height: 38

        Row {
            anchors.centerIn: parent
            spacing: 8

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                glyph: Icons.prev
                size: 30
                iconSize: 12
                enabled: Media.player ? Media.player.canGoPrevious !== false : false
                onClicked: Media.previous()
            }

            Rectangle {
                width: 38
                height: 38
                radius: Theme.radiusTile
                color: playMouse.containsMouse ? Theme.accentHover : Theme.accent
                opacity: Media.player && Media.player.canTogglePlaying === false ? 0.45 : 1
                scale: playMouse.pressed ? 0.95 : 1

                Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                Text {
                    anchors.centerIn: parent
                    text: Media.playing ? Icons.pause : Icons.play
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: Theme.accentFg
                }

                MouseArea {
                    id: playMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Media.toggle()
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                glyph: Icons.next
                size: 30
                iconSize: 12
                enabled: Media.player ? Media.player.canGoNext !== false : false
                onClicked: Media.next()
            }
        }
    }
}

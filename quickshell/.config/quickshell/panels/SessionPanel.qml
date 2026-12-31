import QtQuick
import Quickshell
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 340
    spacing: 6

    property string pending: ""
    property string pendingLabel: ""
    property int countdown: 0

    function cancelPending() {
        countdownTimer.stop();
        card.pending = "";
        card.pendingLabel = "";
        card.countdown = 0;
    }

    function startConfirm(action, label) {
        card.pending = action;
        card.pendingLabel = label;
        card.countdown = 3;
        countdownTimer.restart();
    }

    function runAction(action) {
        ShellState.closePanel();
        if (action === "logout")
            Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"]);
        else if (action === "reboot")
            Quickshell.execDetached(["systemctl", "reboot"]);
        else if (action === "poweroff")
            Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        onTriggered: {
            card.countdown -= 1;
            if (card.countdown <= 0) {
                countdownTimer.stop();
                const act = card.pending;
                card.pending = "";
                card.pendingLabel = "";
                card.countdown = 0;
                card.runAction(act);
            }
        }
    }

    component ActionRow: Rectangle {
        id: row
        property string glyph: ""
        property string label: ""
        property string hint: ""
        property bool danger: false
        signal clicked()
        width: parent ? parent.width : 0
        height: 42
        radius: Theme.radiusControl
        color: rowMouse.containsMouse ? Theme.hoverStrong : Theme.card
        border.width: 1
        border.color: rowMouse.containsMouse ? Theme.lineStrong : Theme.line

        Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

        Row {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 10
            spacing: 10

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 26
                height: 26
                radius: Theme.radiusChip
                color: row.danger ? Theme.errorSoft : Theme.alpha(Theme.fg, 0.04)

                Text {
                    anchors.centerIn: parent
                    text: row.glyph
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    color: row.danger ? Theme.error : (rowMouse.containsMouse ? Theme.accent : Theme.muted)

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 26 - hintText.width - 34
                text: row.label
                elide: Text.ElideRight
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
                color: row.danger ? Theme.error : Theme.fg
            }

            Text {
                id: hintText
                anchors.verticalCenter: parent.verticalCenter
                text: row.hint.toUpperCase()
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.letterSpacing: 0.8
                color: Theme.faint
            }
        }

        MouseArea {
            id: rowMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: row.clicked()
        }
    }

    // Cabecera
    Item {
        width: parent.width
        height: 36

        Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                text: I18n.t("Sesión")
                font.family: Theme.fontSans
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.fg
            }
            Text {
                text: I18n.t("USUARIO · %1", Quickshell.env("USER")).toUpperCase()
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.letterSpacing: 0.9
                color: Theme.faint
            }
        }
    }

    ActionRow {
        glyph: Icons.lock
        label: I18n.t("Bloquear")
        hint: "Super+Esc"
        onClicked: ShellState.requestLock()
    }
    ActionRow {
        glyph: Icons.moon
        label: I18n.t("Suspender")
        hint: I18n.t("bloquea")
        onClicked: ShellState.requestLockAndSuspend()
    }
    ActionRow {
        glyph: Icons.logout
        label: I18n.t("Cerrar sesión")
        onClicked: card.startConfirm("logout", I18n.t("Cerrar sesión"))
    }
    ActionRow {
        glyph: Icons.reboot
        label: I18n.t("Reiniciar")
        onClicked: card.startConfirm("reboot", I18n.t("Reiniciar"))
    }
    ActionRow {
        glyph: Icons.power
        label: I18n.t("Apagar")
        danger: true
        onClicked: card.startConfirm("poweroff", I18n.t("Apagar"))
    }

    // Confirmación con cuenta atrás
    Rectangle {
        visible: card.pending !== ""
        width: parent.width
        height: 38
        radius: Theme.radiusControl
        color: Theme.errorSoft
        border.width: 1
        border.color: Theme.errorBorder

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - cancelBtn.width - 28
            text: I18n.t("%1 en %2 s…", card.pendingLabel, card.countdown)
            elide: Text.ElideRight
            font.family: Theme.fontSans
            font.pixelSize: 11
            font.weight: Font.Medium
            color: Theme.fg
        }

        TextButton {
            id: cancelBtn
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            compact: true
            outlined: true
            label: I18n.t("Cancelar")
            onClicked: card.cancelPending()
        }
    }
}

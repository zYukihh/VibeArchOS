import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.services
import qs.components

// Agente polkit propio: registra org.freedesktop.PolicyKit1.Agent y muestra
// un diálogo centrado en el monitor enfocado cuando una app pide privilegios.
PanelWindow {
    id: root

    readonly property ShellScreen targetScreen: {
        const name = Hyprland.focusedMonitor?.name ?? "";
        const screens = Quickshell.screens || [];
        for (let i = 0; i < screens.length; i++) {
            if (screens[i].name === name)
                return screens[i];
        }
        return screens.length > 0 ? screens[0] : null;
    }
    screen: root.targetScreen

    readonly property bool shown: agent.isActive === true && agent.flow !== null
    readonly property var flow: agent.flow

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    color: "transparent"
    visible: root.shown
    WlrLayershell.namespace: "quickshell-polkit"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.exclusiveZone: 0

    property string password: ""
    property string errorText: ""

    function focusInput() {
        input.forceActiveFocus();
    }

    function reset() {
        root.password = "";
        root.errorText = "";
        input.text = "";
    }

    function submit() {
        const f = root.flow;
        if (!f || f.isCompleted)
            return;
        if (f.isResponseRequired && root.password === "")
            return;
        const value = root.password;
        root.password = "";
        input.text = "";
        try {
            f.submit(value);
        } catch (e) {
            root.errorText = I18n.t("No se pudo enviar la respuesta");
        }
    }

    function cancel() {
        const f = root.flow;
        if (f) {
            try {
                f.cancelAuthenticationRequest();
            } catch (e) {}
        }
    }

    onShownChanged: {
        if (root.shown) {
            root.reset();
            Qt.callLater(() => root.focusInput());
        }
    }

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: {
            root.reset();
            Qt.callLater(() => root.focusInput());
        }
        onIsActiveChanged: {
            if (agent.isActive) {
                root.reset();
                Qt.callLater(() => root.focusInput());
            } else {
                root.reset();
            }
        }
    }

    Connections {
        target: root.flow
        function onAuthenticationFailed() {
            root.errorText = I18n.t("Autenticación fallida. Inténtalo de nuevo.");
            root.password = "";
            input.text = "";
            Qt.callLater(() => root.focusInput());
        }
        function onAuthenticationRequestCancelled() {
            root.reset();
        }
    }

    // Fondo transparente: el escritorio se ve normal; solo se pinta la tarjeta.
    Item {
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
        }
    }

    // Tarjeta
    Rectangle {
        id: cardBox
        anchors.centerIn: parent
        width: 416
        height: cardCol.implicitHeight + 40
        radius: Theme.radiusCard
        color: "transparent"
        border.width: 1
        border.color: Theme.lineStrong

        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.panelTop }
            GradientStop { position: 1.0; color: Theme.panelBottom }
        }

        Rectangle {
            x: 1
            y: 0
            width: parent.width - 2
            height: 1
            color: Theme.alpha(Theme.fg, 0.055)
        }

        Column {
            id: cardCol
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 20
            width: parent.width - 40
            spacing: 11

            Row {
                width: parent.width
                spacing: 12

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    height: 34
                    radius: Theme.radiusTile
                    color: Theme.accentSoftBg
                    border.width: 1
                    border.color: Theme.accentBorder

                    Text {
                        anchors.centerIn: parent
                        text: Icons.shield
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        color: Theme.accent
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 46
                    spacing: 2

                    Text {
                        width: parent.width
                        text: I18n.t("Se requiere autenticación")
                        font.family: Theme.fontSans
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }
                    Text {
                        width: parent.width
                        text: root.flow ? String(root.flow.message || "") : ""
                        wrapMode: Text.Wrap
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        color: Theme.fgDim
                    }
                }
            }

            Rectangle {
                visible: root.errorText !== "" || (root.flow && String(root.flow.supplementaryMessage || "") !== "")
                width: parent.width
                height: msgText.implicitHeight + 16
                radius: Theme.radiusSmall
                color: Theme.errorSoft
                border.width: 1
                border.color: Theme.errorBorder

                Text {
                    id: msgText
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.topMargin: 9
                    verticalAlignment: Text.AlignVCenter
                    text: root.errorText !== "" ? root.errorText
                        : String(root.flow?.supplementaryMessage || "")
                    wrapMode: Text.Wrap
                    font.family: Theme.fontSans
                    font.pixelSize: 10
                    color: Theme.error
                }
            }

            Text {
                width: parent.width
                text: root.flow && String(root.flow.inputPrompt || "") !== ""
                    ? String(root.flow.inputPrompt) : I18n.t("Contraseña")
                font.family: Theme.fontMono
                font.pixelSize: 8
                font.weight: Font.DemiBold
                font.letterSpacing: 1.0
                color: Theme.faint
            }

            Rectangle {
                width: parent.width
                height: 40
                radius: Theme.radiusControl
                color: Theme.field
                border.width: 1
                border.color: input.activeFocus ? Theme.accentBorder : Theme.line

                Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: root.flow && root.flow.responseVisible ? TextInput.Normal : TextInput.Password
                    selectByMouse: true
                    color: Theme.fg
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentFg
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    clip: true
                    onTextChanged: root.password = text
                    onAccepted: root.submit()
                    Keys.onEscapePressed: event => {
                        root.cancel();
                        event.accepted = true;
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8
                layoutDirection: Qt.RightToLeft

                TextButton {
                    compact: true
                    active: true
                    outlined: true
                    label: I18n.t("Aceptar")
                    enabled: !root.flow || !root.flow.isCompleted
                    onClicked: root.submit()
                }
                TextButton {
                    compact: true
                    outlined: true
                    label: I18n.t("Cancelar")
                    onClicked: root.cancel()
                }
            }
        }
    }
}

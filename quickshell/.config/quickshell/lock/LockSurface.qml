import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Pam
import qs.services

// Superficie de bloqueo por monitor: fondo capturado y desenfocado, reloj,
// fecha y desbloqueo con PAM (servicio login).
Item {
    id: root

    property double lockedAt: 0
    property string bgPath: ""
    property bool active: false

    property string password: ""
    property string message: ""
    property bool failed: false
    property bool busy: false
    property date now: new Date()

    signal unlockRequested()

    // Margen de gracia: Esc sin contraseña justo después de bloquear.
    readonly property int graceMs: 1500
    readonly property bool graceActive: root.active && root.lockedAt > 0 && (Date.now() - root.lockedAt) < root.graceMs

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    function clearError() {
        root.message = "";
        root.failed = false;
    }

    function focusField() {
        input.forceActiveFocus();
    }

    function submit() {
        if (root.busy || root.password === "")
            return;
        root.busy = true;
        root.clearError();
        pam.start();
    }

    function fail(msg) {
        root.busy = false;
        root.password = "";
        input.text = "";
        root.failed = true;
        root.message = msg;
        input.forceActiveFocus();
    }

    function handleEscape() {
        if (root.password !== "") {
            root.password = "";
            input.text = "";
            root.clearError();
            return;
        }
        if (root.busy)
            return;
        if (root.graceActive)
            root.unlockRequested();
    }

    onActiveChanged: {
        if (root.active) {
            root.password = "";
            root.busy = false;
            root.clearError();
            input.text = "";
            Qt.callLater(() => root.focusField());
        } else {
            if (root.busy) {
                try {
                    pam.abort();
                } catch (e) {}
            }
            root.busy = false;
            root.password = "";
            input.text = "";
            root.clearError();
        }
    }

    PamContext {
        id: pam
        config: "login"
        onPamMessage: {
            if (this.responseRequired)
                this.respond(root.password);
        }
        onCompleted: result => {
            if (result === PamResult.Success) {
                root.password = "";
                input.text = "";
                root.busy = false;
                root.unlockRequested();
            } else {
                root.fail(I18n.t("Contraseña incorrecta"));
            }
        }
        onError: {
            root.fail(I18n.t("Error de autenticación"));
        }
    }

    // Fondo: captura desenfocada o color de fondo del tema
    Rectangle {
        anchors.fill: parent
        color: Theme.bg
    }

    Item {
        id: bgShot
        anchors.fill: parent
        visible: false

        Image {
            id: bgImage
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            cache: false
            asynchronous: false
            source: root.bgPath !== "" ? "file://" + root.bgPath : ""
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: bgShot
        blurEnabled: true
        blur: 0.85
        visible: bgImage.status === Image.Ready
        opacity: bgImage.status === Image.Ready ? 1 : 0
    }

    Rectangle {
        anchors.fill: parent
        visible: bgImage.status === Image.Ready
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(Theme.bg.r * 0.28, Theme.bg.g * 0.28, Theme.bg.b * 0.28, 0.52) }
            GradientStop { position: 0.55; color: Qt.rgba(Theme.bg.r * 0.20, Theme.bg.g * 0.20, Theme.bg.b * 0.20, 0.60) }
            GradientStop { position: 1.0; color: Qt.rgba(0.0, 0.0, 0.0, 0.80) }
        }
    }

    // Captura de clics para recuperar el foco del campo
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onPressed: root.focusField()
        onPositionChanged: root.focusField()
    }

    // Tarjeta central con cristal degradado y acento del tema
    Rectangle {
        id: cardBox
        anchors.centerIn: parent
        width: 392
        height: cardCol.implicitHeight + 48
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
            anchors.topMargin: 24
            width: parent.width - 44
            spacing: 12

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatDateTime(root.now, "HH:mm")
                font.family: Theme.fontSans
                font.pixelSize: 64
                font.weight: Font.DemiBold
                color: Theme.fg
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: I18n.longDate(root.now)
                font.family: Theme.fontSans
                font.pixelSize: 12
                color: Theme.muted
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: userRow.implicitWidth + 16
                height: 28
                radius: Theme.radiusChip
                color: Theme.card
                border.width: 1
                border.color: Theme.line

                Row {
                    id: userRow
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        height: 20
                        radius: Theme.radiusChip
                        color: Theme.accentSoftBg

                        Text {
                            anchors.centerIn: parent
                            text: Icons.user
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            color: Theme.accent
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Quickshell.env("USER")
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }
                }
            }

            // Campo de contraseña
            Rectangle {
                width: parent.width
                height: 44
                radius: Theme.radiusControl
                color: Theme.field
                border.width: 1
                border.color: input.activeFocus ? Theme.accentBorder
                    : (root.failed ? Theme.errorBorder : Theme.line)

                Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 13
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.failed ? Icons.warning : Icons.lock
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    color: root.failed ? Theme.error : (input.activeFocus ? Theme.accent : Theme.muted)
                }

                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: 38
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    color: Theme.fg
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentFg
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    clip: true
                    enabled: root.active
                    onTextChanged: root.password = text
                    onAccepted: root.submit()
                    Keys.onEscapePressed: event => {
                        root.handleEscape();
                        event.accepted = true;
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: input.text === ""
                        text: I18n.t("Contraseña")
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.faint
                    }
                }
            }

            Text {
                visible: root.message !== ""
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.message
                font.family: Theme.fontSans
                font.pixelSize: 11
                color: Theme.error
            }

            // Botón desbloquear
            Rectangle {
                width: parent.width
                height: 40
                radius: Theme.radiusControl
                color: unlockMouse.containsMouse ? Theme.accentHover : Theme.accent
                opacity: root.password === "" || root.busy ? 0.55 : 1

                Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                Behavior on opacity { NumberAnimation { duration: Theme.motionFast } }

                Text {
                    anchors.centerIn: parent
                    text: root.busy ? I18n.t("Comprobando…") : I18n.t("Desbloquear")
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Theme.accentFg
                }

                MouseArea {
                    id: unlockMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.submit()
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.graceActive ? I18n.t("Esc para cancelar el bloqueo · Intro para desbloquear")
                    : I18n.t("Intro para desbloquear · Esc para borrar")
                font.family: Theme.fontSans
                font.pixelSize: 10
                color: Theme.faint
            }
        }
    }
}

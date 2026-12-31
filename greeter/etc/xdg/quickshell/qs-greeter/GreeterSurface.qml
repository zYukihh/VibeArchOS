import QtQuick
import Quickshell
import Quickshell.Services.Greetd

// Interfaz del greeter: fondo, reloj, tarjeta de inicio de sesión (cuenta,
// sesión y contraseña) y diálogo con greetd (Quickshell.Services.Greetd).
Item {
    id: root

    property bool primary: true
    property bool showCard: true
    property string monitorName: ""
    readonly property bool compact: root.width < 820 || root.height < 720

    readonly property var users: GreeterData.users
    readonly property var sessions: GreeterData.sessions
    readonly property var currentUser: root.users.length > 0 ? root.users[Math.max(0, Math.min(root.userIndex, root.users.length - 1))] : null
    readonly property var currentSession: root.sessions.length > 0 ? root.sessions[Math.max(0, Math.min(root.sessionIndex, root.sessions.length - 1))] : null

    readonly property bool authenticating: Greetd.state === GreetdState.Authenticating
    readonly property bool readyToLaunch: Greetd.state === GreetdState.ReadyToLaunch
    readonly property bool launching: Greetd.state === GreetdState.Launching || root.launchRequested
    readonly property bool busy: root.authenticating || root.readyToLaunch || root.launching

    readonly property string displayStatus: root.statusMessage !== "" ? root.statusMessage
        : (GreeterData.loadError !== "" ? GreeterData.loadError
            : (!Greetd.available ? "Sin conexión con greetd (GREETD_SOCK)" : ""))
    readonly property bool displayError: root.statusMessage !== "" ? root.statusIsError : (GreeterData.loadError !== "" || !Greetd.available)

    property int userIndex: 0
    property int sessionIndex: 0
    property string password: ""
    property string pendingPassword: ""
    property string statusMessage: ""
    property bool statusIsError: false
    property bool launchRequested: false
    property date now: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    Timer {
        id: focusTimer
        interval: 280
        repeat: false
        onTriggered: {
            if (root.primary && !root.busy && input.enabled)
                input.forceActiveFocus();
        }
    }

    function greeting() {
        return I18n.greeting(root.now.getHours());
    }

    function dateLabel() {
        return I18n.longDate(root.now);
    }

    function initialFor(user) {
        if (!user)
            return "?";
        const src = String(user.fullName || user.name || "?");
        return src.charAt(0).toUpperCase();
    }

    function displayName(user) {
        if (!user)
            return "";
        const full = String(user.fullName || "").trim();
        const name = String(user.name || "");
        return (full !== "" && full.toLowerCase() !== name.toLowerCase()) ? full : name;
    }

    function subtitleFor(user) {
        if (!user)
            return "";
        const full = String(user.fullName || "").trim();
        const name = String(user.name || "");
        return (full !== "" && full.toLowerCase() !== name.toLowerCase()) ? "@" + name : I18n.t("Cuenta local");
    }

    function clearStatus() {
        root.statusMessage = "";
        root.statusIsError = false;
    }

    function setStatus(msg, isError) {
        root.statusMessage = String(msg || "");
        root.statusIsError = isError === true;
    }

    function selectUser(i) {
        if (root.busy)
            return;
        root.userIndex = i;
        root.password = "";
        input.text = "";
        root.clearStatus();
        input.forceActiveFocus();
    }

    function selectSession(i) {
        if (root.busy)
            return;
        root.sessionIndex = i;
        if (root.statusIsError)
            root.clearStatus();
    }

    function stepSession(delta) {
        if (root.busy || root.sessions.length === 0)
            return;
        const n = root.sessions.length;
        root.selectSession((root.sessionIndex + delta + n) % n);
    }

    function submit() {
        if (root.busy)
            return;
        root.clearStatus();
        if (!Greetd.available) {
            root.setStatus(I18n.t("greetd no está disponible (falta GREETD_SOCK)"), true);
            return;
        }
        if (!root.currentUser) {
            root.setStatus(I18n.t("No se encontró ningún usuario disponible"), true);
            return;
        }
        if (root.password === "") {
            root.setStatus(I18n.t("Introduce tu contraseña para continuar"), true);
            input.forceActiveFocus();
            return;
        }
        root.pendingPassword = root.password;
        root.password = "";
        input.text = "";
        root.launchRequested = false;
        if (Greetd.state === GreetdState.Inactive) {
            Greetd.createSession(String(root.currentUser.name));
        } else {
            Greetd.cancelSession();
            Greetd.createSession(String(root.currentUser.name));
        }
    }

    function cancelAuth() {
        if (!root.busy) {
            if (root.statusMessage !== "")
                root.clearStatus();
            return;
        }
        root.pendingPassword = "";
        root.password = "";
        input.text = "";
        root.launchRequested = false;
        Greetd.cancelSession();
        root.setStatus(I18n.t("Inicio de sesión cancelado"), false);
        focusTimer.restart();
    }

    function launchCurrent() {
        const s = root.currentSession;
        if (!s || !s.exec || s.exec.length === 0) {
            root.setStatus(I18n.t("No hay ninguna sesión gráfica disponible"), true);
            Greetd.cancelSession();
            return;
        }
        const env = ["XDG_SESSION_CLASS=user"];
        if (s.type === "wayland")
            env.push("XDG_SESSION_TYPE=wayland");
        else if (s.type === "x11")
            env.push("XDG_SESSION_TYPE=x11");
        const dn = String(s.desktopNames || s.id || "");
        if (dn !== "") {
            env.push("XDG_CURRENT_DESKTOP=" + dn);
            env.push("XDG_SESSION_DESKTOP=" + dn);
        }
        if (s.id)
            env.push("DESKTOP_SESSION=" + String(s.id));
        env.push("PATH=/usr/local/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin");
        root.launchRequested = true;
        root.setStatus(I18n.t("Iniciando %1…", String(s.name || I18n.t("sesión"))), false);
        Greetd.launch(s.exec, env, true);
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            const msg = String(message || "");
            if (responseRequired) {
                if (root.pendingPassword !== "") {
                    const pwd = root.pendingPassword;
                    root.pendingPassword = "";
                    Greetd.respond(pwd);
                } else {
                    Greetd.cancelSession();
                    root.setStatus(I18n.t("Se requiere una respuesta adicional no disponible"), true);
                }
            } else if (error && msg !== "") {
                root.setStatus(msg, true);
            }
        }

        function onAuthFailure(message) {
            console.log("[Greeter] authFailure: " + String(message || ""));
            root.pendingPassword = "";
            root.launchRequested = false;
            root.password = "";
            input.text = "";
            root.setStatus(I18n.t("Contraseña incorrecta. Inténtalo de nuevo."), true);
        }

        function onReadyToLaunch() {
            root.launchCurrent();
        }

        function onError(message) {
            console.log("[Greeter] greetd error: " + String(message || ""));
            root.pendingPassword = "";
            root.launchRequested = false;
            root.password = "";
            input.text = "";
            root.setStatus(I18n.t("No se pudo iniciar la sesión: %1", String(message || I18n.t("error de greetd"))), true);
        }

        function onLaunched() {
            root.launchRequested = false;
        }

        function onStateChanged() {
            if (Greetd.state === GreetdState.Inactive) {
                root.launchRequested = false;
                focusTimer.restart();
            }
        }
    }

    Connections {
        target: GreeterData

        function onUsersChanged() {
            const list = root.users;
            if (list && list.length > 0)
                root.userIndex = Math.max(0, Math.min(root.userIndex, list.length - 1));
        }

        function onSessionsChanged() {
            const list = root.sessions;
            if (!list || list.length === 0)
                return;
            let idx = 0;
            for (let i = 0; i < list.length; i++) {
                const s = list[i];
                const label = (String(s.id || "") + " " + String(s.name || "")).toLowerCase();
                if (label.indexOf("hyprland") >= 0) {
                    idx = i;
                    break;
                }
            }
            root.sessionIndex = idx;
        }
    }

    Component.onCompleted: {
        if (root.primary) {
            input.forceActiveFocus();
            focusTimer.restart();
        }
    }

    Keys.onEscapePressed: event => {
        root.cancelAuth();
        event.accepted = true;
    }

    // ------------------------------- FONDO -------------------------------
    GreeterBackground {
        anchors.fill: parent
    }

    // Clic en cualquier parte devuelve el foco a la contraseña.
    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (!root.busy && input.enabled)
                input.forceActiveFocus();
        }
    }

    // --------------------------- RELOJ / CABECERA ---------------------------
    Column {
        visible: !root.compact
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: Math.round(root.width * 0.055)
        anchors.topMargin: Math.round(root.height * 0.055)
        spacing: 4

        Row {
            spacing: 8

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                radius: 5
                color: Theme.accent

                Text {
                    anchors.centerIn: parent
                    text: "\uf009"
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    color: Theme.accentFg
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("QUICKSHELL · INICIO DE SESIÓN")
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.letterSpacing: 1.2
                color: Theme.alpha(Theme.fg, 0.76)
            }
        }

        Text {
            text: Qt.formatDateTime(root.now, "HH:mm")
            font.family: Theme.fontSans
            font.pixelSize: Math.max(44, Math.min(68, Math.round(root.height * 0.058)))
            font.weight: Font.DemiBold
            color: Theme.fg
        }

        Text {
            text: root.dateLabel()
            font.family: Theme.fontSans
            font.pixelSize: 14
            color: Theme.alpha(Theme.fg, 0.76)
        }
    }

    // Marca compacta para pantallas pequeñas.
    Rectangle {
        visible: root.compact
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 16
        width: compactBrand.implicitWidth + 22
        height: 26
        radius: Theme.radiusChip
        color: Theme.alpha(Theme.bgDeep, 0.55)
        border.width: 1
        border.color: Theme.lineStrong

        Text {
            id: compactBrand
            anchors.centerIn: parent
            text: I18n.t("QUICKSHELL · INICIO DE SESIÓN")
            font.family: Theme.fontMono
            font.pixelSize: 9
            font.letterSpacing: 1.1
            color: Theme.alpha(Theme.fg, 0.78)
        }
    }

    // Píldora con el nombre del equipo.
    Rectangle {
        visible: !root.compact
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: Math.round(root.width * 0.045)
        anchors.topMargin: Math.round(root.height * 0.055)
        width: hostRow.implicitWidth + 22
        height: 28
        radius: Theme.radiusChip
        color: Theme.alpha(Theme.bgDeep, 0.55)
        border.width: 1
        border.color: Theme.lineStrong

        Row {
            id: hostRow
            anchors.centerIn: parent
            spacing: 7

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 7
                radius: 3.5
                color: Theme.success

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: true
                    NumberAnimation { from: 1.0; to: 0.3; duration: 900; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.3; to: 1.0; duration: 900; easing.type: Easing.InOutSine }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: GreeterData.host !== "" ? GreeterData.host : "equipo"
                font.family: Theme.fontMono
                font.pixelSize: 10
                color: Theme.alpha(Theme.fg, 0.84)
            }
        }
    }

    // ----------------------------- TARJETA CENTRAL -----------------------------
    Item {
        id: cardHolder
        visible: root.showCard
        anchors.centerIn: parent
        width: Math.min(440, root.width - (root.compact ? 24 : 48))
        height: card.implicitHeight
        opacity: 0

        transform: Translate {
            id: cardSlide
            y: 0
        }

        ParallelAnimation {
            id: introAnim
            NumberAnimation {
                target: cardHolder
                property: "opacity"
                from: 0
                to: 1
                duration: 380
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: cardSlide
                property: "y"
                from: 20
                to: 0
                duration: 440
                easing.type: Easing.OutCubic
            }
        }

        Component.onCompleted: introAnim.start()

        Rectangle {
            id: card
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            implicitHeight: col.implicitHeight + (root.compact ? 40 : 52)
            height: implicitHeight
            radius: root.compact ? 12 : Theme.radiusCard
            color: "transparent"
            border.width: 1
            border.color: Theme.alpha(Theme.fg, 0.13)

            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.alpha(Theme.surfaceAlt, 0.90) }
                GradientStop { position: 0.40; color: Theme.alpha(Theme.surface, 0.92) }
                GradientStop { position: 1.0; color: Theme.alpha(Theme.bg, 0.95) }
            }

            Rectangle {
                x: 1
                y: 0
                width: parent.width - 2
                height: 1
                color: Theme.alpha(Theme.fg, 0.06)
            }

            Column {
                id: col
                x: root.compact ? 18 : 22
                y: root.compact ? 18 : 22
                width: card.width - x * 2
                spacing: root.compact ? 10 : 13

                // Cabecera
                Row {
                    width: parent.width
                    spacing: 12

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 40
                        radius: Theme.radiusTile
                        color: Theme.accent
                        border.width: 1
                        border.color: Theme.alpha(Theme.fg, 0.10)

                        Text {
                            anchors.centerIn: parent
                            text: "\uf023"
                            font.family: Theme.fontMono
                            font.pixelSize: 15
                            color: Theme.accentFg
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 55
                        spacing: 1

                        Text {
                            width: parent.width
                            text: root.greeting()
                            elide: Text.ElideRight
                            font.family: Theme.fontSans
                            font.pixelSize: 19
                            font.weight: Font.DemiBold
                            color: Theme.fg
                        }

                        Text {
                            width: parent.width
                            text: I18n.t("Elige tu sesión e inicia sesión")
                            elide: Text.ElideRight
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            color: Theme.muted
                        }
                    }
                }

                // Cuenta
                Column {
                    width: parent.width
                    spacing: 7

                    Text {
                        text: I18n.t("CUENTA")
                        font.family: Theme.fontSans
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.4
                        color: Theme.muted
                    }

                    Flow {
                        width: parent.width
                        spacing: 8

                        Repeater {
                            model: root.users

                            delegate: Rectangle {
                                id: userPill
                                required property var modelData
                                required property int index
                                readonly property bool selected: index === root.userIndex

                                width: userRow.implicitWidth + 20
                                height: 40
                                radius: Theme.radiusTile
                                color: selected ? Theme.accentSoftBg
                                    : (userMouse.containsMouse ? Theme.hover : Theme.card)
                                border.width: 1
                                border.color: selected ? Theme.accentBorder
                                    : (userMouse.containsMouse ? Theme.lineStrong : Theme.line)
                                opacity: root.busy ? 0.6 : 1

                                Behavior on color { ColorAnimation { duration: 130 } }
                                Behavior on border.color { ColorAnimation { duration: 130 } }

                                Row {
                                    id: userRow
                                    anchors.centerIn: parent
                                    spacing: 9

                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 26
                                        height: 26
                                        radius: 13
                                        color: userPill.selected ? Theme.accent : Theme.alpha(Theme.fg, 0.08)

                                        Text {
                                            anchors.centerIn: parent
                                            text: root.initialFor(userPill.modelData)
                                            font.family: Theme.fontSans
                                            font.pixelSize: 12
                                            font.weight: Font.Bold
                                            color: userPill.selected ? Theme.accentFg : Theme.fg
                                        }
                                    }

                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 0

                                        Text {
                                            text: root.displayName(userPill.modelData)
                                            font.family: Theme.fontSans
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            color: Theme.fg
                                        }

                                        Text {
                                            text: root.subtitleFor(userPill.modelData)
                                            font.family: Theme.fontSans
                                            font.pixelSize: 10
                                            color: Theme.muted
                                        }
                                    }

                                    Text {
                                        visible: userPill.selected
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "\uf00c"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                        color: Theme.accent
                                    }
                                }

                                MouseArea {
                                    id: userMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    enabled: !root.busy
                                    onClicked: root.selectUser(index)
                                }
                            }
                        }
                    }

                    Text {
                        visible: GreeterData.loaded && root.users.length === 0
                        text: I18n.t("No se encontraron usuarios locales")
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        color: Theme.error
                    }
                }

                // Sesión
                Column {
                    width: parent.width
                    spacing: 7

                    Text {
                        text: I18n.t("SESIÓN")
                        font.family: Theme.fontSans
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.4
                        color: Theme.muted
                    }

                    Flow {
                        width: parent.width
                        spacing: 8

                        Repeater {
                            model: root.sessions

                            delegate: Rectangle {
                                id: sessionPill
                                required property var modelData
                                required property int index
                                readonly property bool selected: index === root.sessionIndex

                                width: sessionRow.implicitWidth + 20
                                height: 34
                                radius: Theme.radiusControl
                                color: selected ? "transparent"
                                    : (sessionMouse.containsMouse ? Theme.alpha(Theme.accent, 0.10) : Theme.card)
                                border.width: selected ? 0 : 1
                                border.color: sessionMouse.containsMouse ? Theme.accentBorder : Theme.line
                                opacity: root.busy ? 0.65 : 1

                                Behavior on color { ColorAnimation { duration: 130 } }
                                Behavior on border.color { ColorAnimation { duration: 130 } }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: parent.radius
                                    visible: sessionPill.selected
                                    color: Theme.accent
                                }

                                Row {
                                    id: sessionRow
                                    anchors.centerIn: parent
                                    spacing: 7

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: sessionPill.modelData.type === "x11" ? "\uf108" : "\uf2d0"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 11
                                        color: sessionPill.selected ? Theme.accentFg : Theme.accent
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: String(sessionPill.modelData.name || "")
                                        font.family: Theme.fontSans
                                        font.pixelSize: 12
                                        font.weight: sessionPill.selected ? Font.DemiBold : Font.Medium
                                        color: sessionPill.selected ? Theme.accentFg : Theme.fg
                                    }
                                }

                                MouseArea {
                                    id: sessionMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    enabled: !root.busy
                                    onClicked: root.selectSession(index)
                                }
                            }
                        }
                    }

                    Text {
                        visible: GreeterData.loaded && root.sessions.length === 0
                        text: I18n.t("No se encontraron sesiones gráficas")
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        color: Theme.error
                    }
                }

                // Contraseña
                Rectangle {
                    id: field
                    width: parent.width
                    height: 46
                    radius: Theme.radiusControl
                    color: Theme.field
                    border.width: 1
                    border.color: input.activeFocus ? Theme.accentBorder
                        : (root.displayError ? Theme.errorBorder : Theme.line)
                    opacity: root.busy ? 0.78 : 1

                    Behavior on border.color { ColorAnimation { duration: 140 } }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 15
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uf023"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: input.activeFocus ? Theme.accent : Theme.muted
                    }

                    TextInput {
                        id: input
                        anchors.fill: parent
                        anchors.leftMargin: 42
                        anchors.rightMargin: 56
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        passwordMaskDelay: 0
                        color: Theme.fg
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.accentFg
                        font.family: Theme.fontSans
                        font.pixelSize: 14
                        clip: true
                        enabled: !root.busy
                        focus: root.primary

                        onTextChanged: root.password = text
                        onAccepted: root.submit()

                        Keys.onEscapePressed: event => {
                            root.cancelAuth();
                            event.accepted = true;
                        }
                        Keys.onUpPressed: event => {
                            root.stepSession(-1);
                            event.accepted = true;
                        }
                        Keys.onDownPressed: event => {
                            root.stepSession(1);
                            event.accepted = true;
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text === "" && !root.busy
                            text: I18n.t("Contraseña")
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            color: Theme.alpha(Theme.muted, 0.86)
                        }
                    }

                    // Botón de entrar (dentro del campo)
                    Rectangle {
                        id: submitBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 34
                        radius: Theme.radiusControl
                        color: Theme.accent
                        opacity: root.busy || root.password === "" ? 0.5 : 1

                        Behavior on opacity { NumberAnimation { duration: 140 } }

                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            color: submitMouse.containsMouse && !root.busy && root.password !== "" ? Theme.alpha(Theme.fg, 0.14) : "transparent"

                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !root.busy
                            text: "\uf061"
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            color: Theme.accentFg
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: root.busy
                            text: "\uf110"
                            font.family: Theme.fontMono
                            font.pixelSize: 14
                            color: Theme.accentFg

                            NumberAnimation on rotation {
                                from: 0
                                to: 360
                                duration: 900
                                loops: Animation.Infinite
                                running: root.busy
                            }
                        }

                        MouseArea {
                            id: submitMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            enabled: !root.busy
                            onClicked: root.submit()
                        }
                    }
                }

                // Estado / error (altura fija para que la tarjeta no baile)
                Item {
                    width: parent.width
                    height: 18

                    Text {
                        anchors.fill: parent
                        text: root.displayStatus
                        visible: text !== ""
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: root.displayError ? Theme.error : Theme.alpha(Theme.fg, 0.74)
                    }
                }

                // Ayuda de teclado
                Item {
                    width: parent.width
                    height: 12

                    Text {
                        anchors.centerIn: parent
                        text: root.busy ? I18n.t("Esc para cancelar") : I18n.t("Intro para entrar  ·  ↑ ↓ cambia de sesión")
                        font.family: Theme.fontSans
                        font.pixelSize: 10
                        color: Theme.alpha(Theme.muted, 0.92)
                    }
                }
            }
        }
    }

    // Pie
    Item {
        visible: !root.compact
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: footRow.implicitWidth
        height: 18

        Row {
            id: footRow
            anchors.centerIn: parent
            spacing: 7

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf023"
                font.family: Theme.fontMono
                font.pixelSize: 9
                color: Theme.accent
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("Quickshell · Sesión gráfica")
                font.family: Theme.fontSans
                font.pixelSize: 10
                color: Theme.alpha(Theme.fg, 0.55)
            }
        }
    }
}

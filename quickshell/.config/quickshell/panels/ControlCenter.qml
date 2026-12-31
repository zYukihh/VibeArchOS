import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import qs.services
import qs.components

PanelCard {
    id: card
    implicitWidth: 424
    spacing: 10

    readonly property real tileWidth: (width - padding * 2 - 18) / 4

    // ------------------------------ RED / WI-FI ------------------------------
    readonly property var wifiDev: {
        const devs = Networking.devices.values || [];
        for (let i = 0; i < devs.length; i++) {
            const d = devs[i];
            if (d && d.type === DeviceType.Wifi)
                return d;
        }
        return null;
    }
    readonly property var wifiNets: {
        const dev = card.wifiDev;
        if (!dev || !dev.networks)
            return [];
        const raw = dev.networks.values ? dev.networks.values : dev.networks;
        const out = [];
        for (let i = 0; i < raw.length; i++) {
            const n = raw[i];
            if (n && n.name)
                out.push(n);
        }
        out.sort((a, b) => {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            if (a.known !== b.known)
                return a.known ? -1 : 1;
            return (Number(b.signalStrength) || 0) - (Number(a.signalStrength) || 0);
        });
        return out.slice(0, 6);
    }
    readonly property string wifiConnectedName: {
        const dev = card.wifiDev;
        if (!dev || !dev.networks)
            return "";
        const raw = dev.networks.values ? dev.networks.values : dev.networks;
        for (let i = 0; i < raw.length; i++) {
            if (raw[i] && raw[i].connected)
                return String(raw[i].name || "");
        }
        return "";
    }
    readonly property bool wifiOn: Networking.wifiEnabled === true
    property var pendingNet: null
    property string wifiPassword: ""
    property string wifiError: ""

    // ------------------------------ BLUETOOTH --------------------------------
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btOn: Bluetooth.defaultAdapter ? Bluetooth.defaultAdapter.enabled === true : false
    readonly property var btDevices: {
        const devs = Bluetooth.devices.values || [];
        const out = [];
        for (let i = 0; i < devs.length; i++) {
            const d = devs[i];
            if (d && (d.paired || d.connected) && (d.name || d.deviceName))
                out.push(d);
        }
        out.sort((a, b) => (b.connected ? 1 : 0) - (a.connected ? 1 : 0));
        return out.slice(0, 4);
    }
    property string btError: ""

    function signalPct(s) {
        const v = Number(s) || 0;
        return Math.round(Math.max(0, Math.min(100, v <= 1 ? v * 100 : v)));
    }

    function connectPending() {
        const n = card.pendingNet;
        if (!n)
            return;
        try {
            n.connectWithPsk(card.wifiPassword);
        } catch (e) {
            card.wifiError = I18n.t("No se pudo conectar: %1", e);
            return;
        }
        card.wifiError = "";
        card.pendingNet = null;
        card.wifiPassword = "";
    }

    function clickNetwork(n) {
        if (!n)
            return;
        if (n.connected)
            return;
        card.wifiError = "";
        const open = n.security === WifiSecurityType.Open;
        if (n.known || open) {
            try {
                n.connect();
            } catch (e) {
                card.wifiError = I18n.t("No se pudo conectar: %1", e);
            }
            card.pendingNet = null;
            card.wifiPassword = "";
        } else {
            card.pendingNet = n;
            card.wifiPassword = "";
            wifiPass.text = "";
        }
    }

    Component.onCompleted: {
        if (card.wifiDev)
            card.wifiDev.scannerEnabled = true;
        Brightness.refresh();
    }
    Component.onDestruction: {
        if (card.wifiDev)
            card.wifiDev.scannerEnabled = false;
    }

    function initialFocus() {
        if (card.pendingNet !== null)
            wifiPass.forceActiveFocus();
    }

    // ------------------------- Componentes reutilizables ----------------------
    component Tile: Rectangle {
        id: tile
        property string glyph: ""
        property string label: ""
        property bool active: false
        signal clicked()
        width: card.tileWidth
        height: 58
        radius: Theme.radiusTile
        color: tile.active
            ? (tileMouse.containsMouse ? Theme.alpha(Theme.accent, 0.18) : Theme.accentSoftBg)
            : (tileMouse.containsMouse ? Theme.hoverStrong : Theme.card)
        border.width: 1
        border.color: tile.active ? Theme.accentBorder : Theme.line

        Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

        Column {
            anchors.centerIn: parent
            spacing: 4

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.glyph
                font.family: Theme.fontMono
                font.pixelSize: 15
                color: tile.active ? Theme.accent : Theme.muted
                Behavior on color { ColorAnimation { duration: Theme.motionFast } }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tile.label
                font.family: Theme.fontSans
                font.pixelSize: 10
                font.weight: Font.Medium
                color: tile.active ? Theme.fg : Theme.fgDim
            }
        }

        Rectangle {
            visible: tile.active
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            width: 12
            height: 2
            radius: 1
            color: Theme.accent
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }

    component SectionHeader: Item {
        property string title: ""
        property string action: ""
        signal actionClicked()
        width: parent ? parent.width : 0
        height: action !== "" ? 24 : 16

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: parent.title
            font.family: Theme.fontMono
            font.pixelSize: 9
            font.weight: Font.DemiBold
            font.letterSpacing: 1.2
            color: Theme.faint
        }
        TextButton {
            visible: parent.action !== ""
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            compact: true
            outlined: true
            label: parent.action
            onClicked: parent.actionClicked()
        }
    }

    component Divider: Rectangle {
        width: parent.width
        height: 1
        color: Theme.line
    }

    // --------------------------------- CABECERA --------------------------------
    Item {
        width: parent.width
        height: 24

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("Centro de control")
            font.family: Theme.fontSans
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Theme.fg
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.shortDate(new Date()).toUpperCase() + " · " + Qt.formatDateTime(new Date(), "HH:mm")
            font.family: Theme.fontMono
            font.pixelSize: 8
            font.letterSpacing: 0.8
            color: Theme.faint
        }
    }

    // ------------------------------ BOTONES RÁPIDOS -----------------------------
    Row {
        width: parent.width
        spacing: 6

        Tile {
            glyph: card.wifiConnectedName !== "" ? Icons.wifi : Icons.networkOff
            label: I18n.t("Wi-Fi")
            active: card.wifiOn
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Tile {
            glyph: Icons.bluetooth
            label: I18n.t("Bluetooth")
            active: card.btOn
            onClicked: {
                if (Bluetooth.defaultAdapter)
                    Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
            }
        }
        Tile {
            glyph: Notifications.dnd ? Icons.bellOff : Icons.bell
            label: I18n.t("No molestar")
            active: Notifications.dnd
            onClicked: Notifications.toggleDnd()
        }
        Tile {
            glyph: Audio.sinkMuted ? Icons.volumeOff : Icons.volumeUp
            label: Audio.sinkMuted ? I18n.t("Silencio") : I18n.t("Sonido")
            active: !Audio.sinkMuted
            onClicked: {
                Audio.toggleSinkMute();
                ShellState.showOsd("volume", Math.round(Audio.sinkVolume * 100), Audio.sinkMuted);
            }
        }
    }

    // ---------------------------------- AUDIO ----------------------------------
    SectionHeader {
        title: I18n.t("AUDIO")
        action: I18n.t("Mezclador")
        onActionClicked: Quickshell.execDetached(["pavucontrol"])
    }

    Rectangle {
        width: parent.width
        height: audioCol.implicitHeight + 16
        radius: Theme.radiusTile
        color: Theme.card
        border.width: 1
        border.color: Theme.line

        Column {
            id: audioCol
            x: 8
            y: 8
            width: parent.width - 16
            spacing: 2

            Row {
                width: parent.width
                height: 26
                spacing: 6

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: Audio.sinkMuted ? Icons.volumeOff : Icons.volumeUp
                    tint: Audio.sinkMuted ? Theme.muted : Theme.fgDim
                    size: 26
                    iconSize: 12
                    onClicked: {
                        Audio.toggleSinkMute();
                        ShellState.showOsd("volume", Math.round(Audio.sinkVolume * 100), Audio.sinkMuted);
                    }
                }
                ShellSlider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 26 - 40 - 12
                    boundValue: Audio.sinkVolume
                    accentColor: Audio.sinkMuted ? Theme.muted : Theme.accent
                    onMovedTo: value => Audio.setSinkVolume(value)
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(Audio.sinkVolume * 100) + "%"
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    color: Theme.fgDim
                }
            }

            Row {
                width: parent.width
                height: 26
                spacing: 6

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: Audio.sourceMuted ? Icons.micOff : Icons.mic
                    tint: Audio.sourceMuted ? Theme.muted : Theme.fgDim
                    size: 26
                    iconSize: 12
                    onClicked: {
                        Audio.toggleSourceMute();
                        ShellState.showOsd("mic", Math.round(Audio.sourceVolume * 100), Audio.sourceMuted);
                    }
                }
                ShellSlider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 26 - 40 - 12
                    boundValue: Audio.sourceVolume
                    accentColor: Audio.sourceMuted ? Theme.muted : Theme.secondary
                    onMovedTo: value => Audio.setSourceVolume(value)
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(Audio.sourceVolume * 100) + "%"
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    color: Theme.fgDim
                }
            }

            Row {
                width: parent.width
                height: 26
                spacing: 6

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: Icons.brightness
                    tint: Theme.warning
                    size: 26
                    iconSize: 12
                    onClicked: Brightness.refresh()
                }
                ShellSlider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 26 - 40 - 12
                    boundValue: Brightness.value / 100
                    accentColor: Theme.warning
                    onMovedTo: value => Brightness.setPercent(Math.round(value * 100))
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    horizontalAlignment: Text.AlignRight
                    text: Brightness.value + "%"
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    color: Theme.fgDim
                }
            }
        }
    }

    // ---------------------------------- WI-FI ----------------------------------
    Divider {}

    SectionHeader {
        title: I18n.t("RED WI-FI")
        action: I18n.t("Redes…")
        onActionClicked: Quickshell.execDetached(["nm-connection-editor"])
    }

    Text {
        visible: !card.wifiOn
        width: parent.width
        text: I18n.t("Wi-Fi desactivado")
        font.family: Theme.fontSans
        font.pixelSize: 11
        color: Theme.muted
    }

    Text {
        visible: card.wifiOn && card.wifiConnectedName !== ""
        width: parent.width
        text: I18n.t("Conectado a %1", card.wifiConnectedName)
        font.family: Theme.fontSans
        font.pixelSize: 10
        color: Theme.success
    }

    Column {
        visible: card.wifiOn
        width: parent.width
        spacing: 2

        Repeater {
            model: card.wifiNets

            delegate: Rectangle {
                id: netRow
                required property var modelData
                width: parent ? parent.width : 0
                height: 34
                radius: Theme.radiusSmall
                color: netRow.modelData.connected
                    ? Theme.alpha(Theme.accent, 0.09)
                    : (netMouse.containsMouse ? Theme.hover : "transparent")
                border.width: 1
                border.color: netRow.modelData.connected ? Theme.accentBorder : "transparent"

                Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: netRow.modelData.security === WifiSecurityType.Open ? Icons.wifi : Icons.lock
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        color: netRow.modelData.connected ? Theme.accent : Theme.alpha(Theme.fg, 0.55)
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 20 - 56 - 16
                        text: netRow.modelData.name
                        elide: Text.ElideRight
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: netRow.modelData.connected ? Font.DemiBold : Font.Normal
                        color: netRow.modelData.connected ? Theme.fg : Theme.fgDim
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 48
                        horizontalAlignment: Text.AlignRight
                        text: netRow.modelData.connected ? I18n.t("Conectada")
                            : (netRow.modelData.known ? I18n.t("Guardada") : card.signalPct(netRow.modelData.signalStrength) + "%")
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        color: netRow.modelData.connected ? Theme.accent : Theme.faint
                    }
                }

                MouseArea {
                    id: netMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.clickNetwork(netRow.modelData)
                }
            }
        }
    }

    // Contraseña para red nueva
    Rectangle {
        visible: card.pendingNet !== null
        width: parent.width
        height: 36
        radius: Theme.radiusControl
        color: Theme.field
        border.width: 1
        border.color: Theme.accentBorder

        TextInput {
            id: wifiPass
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            selectByMouse: true
            color: Theme.fg
            selectionColor: Theme.accent
            selectedTextColor: Theme.accentFg
            font.family: Theme.fontSans
            font.pixelSize: 12
            clip: true
            onTextChanged: card.wifiPassword = text
            onAccepted: card.connectPending()
        }
    }

    Row {
        visible: card.pendingNet !== null
        width: parent.width
        spacing: 6
        height: 26

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - connectBtn.width - cancelBtn.width - 12
            text: card.pendingNet ? I18n.t("Contraseña de «%1»", card.pendingNet.name) : ""
            elide: Text.ElideRight
            font.family: Theme.fontSans
            font.pixelSize: 10
            color: Theme.muted
        }
        TextButton {
            id: connectBtn
            anchors.verticalCenter: parent.verticalCenter
            compact: true
            active: true
            label: I18n.t("Conectar")
            onClicked: card.connectPending()
        }
        TextButton {
            id: cancelBtn
            anchors.verticalCenter: parent.verticalCenter
            compact: true
            outlined: true
            label: I18n.t("Cancelar")
            onClicked: {
                card.pendingNet = null;
                card.wifiPassword = "";
                card.wifiError = "";
            }
        }
    }

    Text {
        visible: card.wifiError !== ""
        width: parent.width
        text: card.wifiError
        wrapMode: Text.Wrap
        font.family: Theme.fontSans
        font.pixelSize: 10
        color: Theme.error
    }

    // -------------------------------- BLUETOOTH --------------------------------
    Divider {}

    SectionHeader {
        title: I18n.t("BLUETOOTH")
        action: I18n.t("Dispositivos…")
        onActionClicked: Quickshell.execDetached(["blueman-manager"])
    }

    Text {
        width: parent.width
        text: card.btAdapter === null ? I18n.t("Sin adaptador Bluetooth")
            : (card.btOn ? I18n.t("Activado · %1", String(card.btAdapter.name || "")) : I18n.t("Desactivado"))
        font.family: Theme.fontSans
        font.pixelSize: 10
        color: Theme.muted
    }

    Column {
        visible: card.btOn && card.btDevices.length > 0
        width: parent.width
        spacing: 2

        Repeater {
            model: card.btDevices

            delegate: Rectangle {
                id: btRow
                required property var modelData
                width: parent ? parent.width : 0
                height: 36
                radius: Theme.radiusSmall
                color: btMouse.containsMouse ? Theme.hover : Theme.card

                Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 5
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Icons.bluetooth
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        color: btRow.modelData.connected ? Theme.accent : Theme.alpha(Theme.fg, 0.5)
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 20 - 86 - 14
                        spacing: -1

                        Text {
                            width: parent.width
                            text: String(btRow.modelData.name || btRow.modelData.deviceName || I18n.t("Dispositivo"))
                            elide: Text.ElideRight
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: btRow.modelData.connected ? Font.DemiBold : Font.Normal
                            color: Theme.fg
                        }
                        Text {
                            text: (btRow.modelData.connected ? I18n.t("Conectado")
                                : (btRow.modelData.paired ? I18n.t("Emparejado") : I18n.t("Disponible")))
                                + (btRow.modelData.batteryAvailable ? " · " + Math.round(btRow.modelData.battery * 100) + "%" : "")
                            font.family: Theme.fontSans
                            font.pixelSize: 10
                            color: btRow.modelData.connected ? Theme.accent : Theme.faint
                        }
                    }
                    TextButton {
                        anchors.verticalCenter: parent.verticalCenter
                        compact: true
                        outlined: true
                        label: btRow.modelData.connected ? I18n.t("Desconectar") : I18n.t("Conectar")
                        onClicked: {
                            try {
                                if (btRow.modelData.connected)
                                    btRow.modelData.disconnect();
                                else
                                    btRow.modelData.connect();
                            } catch (e) {
                                card.btError = String(e);
                            }
                        }
                    }
                }

                MouseArea {
                    id: btMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                }
            }
        }
    }

    Text {
        visible: card.btError !== ""
        width: parent.width
        text: card.btError
        wrapMode: Text.Wrap
        font.family: Theme.fontSans
        font.pixelSize: 10
        color: Theme.error
    }

    // --------------------------------- PIE -------------------------------------
    Divider {}

    Row {
        width: parent.width
        spacing: 6

        TextButton {
            width: (parent.width - 12) / 3
            outlined: true
            glyph: Icons.settings
            label: I18n.t("Ajustes")
            onClicked: ShellState.openPanel("settings", "");
        }
        TextButton {
            width: (parent.width - 12) / 3
            outlined: true
            glyph: Icons.clipboard
            label: I18n.t("Portapapeles")
            onClicked: ShellState.openPanel("clipboard", "");
        }
        TextButton {
            width: (parent.width - 12) / 3
            outlined: true
            glyph: Icons.power
            label: I18n.t("Sesión")
            onClicked: ShellState.openPanel("session", "");
        }
    }
}

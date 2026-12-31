import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import Quickshell.Networking
import qs.services
import qs.components

// Barra flotante de tres islas (izquierda / centro / derecha), una por monitor.
// Diseño contenido: altura 38, radios 11, bordes hairline y acento puntual.
PanelWindow {
    id: root

    property var modelData: null
    screen: modelData

    readonly property string monitorName: {
        const hm = Hyprland.monitorFor(screen);
        return hm && hm.name ? String(hm.name) : String(screen?.name ?? "");
    }
    readonly property bool compact: root.width > 0 && root.width < 1500
    readonly property int islandHeight: Theme.barHeight
    readonly property color tempColor: SystemInfo.temp >= 80 ? Theme.error
        : (SystemInfo.temp >= 65 ? Theme.warning : Theme.secondary)

    // Reloj: se refresca cada segundo.
    property date now: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    function dateLabel() {
        return I18n.shortDate(root.now);
    }

    function workspaceById(id) {
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === id)
                return list[i];
        }
        return null;
    }

    function workspaceOccupied(id) {
        const ws = root.workspaceById(id);
        if (!ws || !ws.toplevels)
            return false;
        const vals = ws.toplevels.values ? ws.toplevels.values : ws.toplevels;
        return vals ? vals.length > 0 : false;
    }

    function activeWorkspaceId() {
        const hm = Hyprland.monitorFor(root.screen);
        const ws = hm ? hm.activeWorkspace : null;
        if (ws && typeof ws.id === "number")
            return ws.id;
        const fw = Hyprland.focusedWorkspace;
        return fw && typeof fw.id === "number" ? fw.id : 1;
    }

    readonly property string windowTitle: {
        const focusMon = root.monitorName;
        const a = Hyprland.activeToplevel;
        const focusedName = Hyprland.focusedMonitor?.name ?? "";
        const wsId = root.activeWorkspaceId();
        const all = Hyprland.toplevels.values;
        if (focusedName === focusMon && a && a.title) {
            const aws = a.workspace;
            if (!aws || typeof aws.id !== "number" || aws.id === wsId)
                return String(a.title);
        }
        for (let i = 0; i < all.length; i++) {
            const t = all[i];
            if (t && t.workspace && t.workspace.id === wsId)
                return String(t.title || "");
        }
        return "";
    }

    // --- Red (estado resumido para el icono) ---
    readonly property var netState: {
        const devs = Networking.devices.values || [];
        let wired = false;
        let wifi = false;
        for (let i = 0; i < devs.length; i++) {
            const d = devs[i];
            if (!d || !d.connected)
                continue;
            if (d.type === DeviceType.Wired)
                wired = true;
            else if (d.type === DeviceType.Wifi)
                wifi = true;
        }
        const enabled = Networking.wifiEnabled;
        const hw = Networking.wifiHardwareEnabled;
        return { wired: wired, wifi: wifi, wifiEnabled: enabled, wifiHw: hw };
    }

    function volumeGlyph() {
        if (Audio.sinkMuted || Audio.sinkVolume <= 0.001)
            return Icons.volumeOff;
        if (Audio.sinkVolume < 0.5)
            return Icons.volumeDown;
        return Icons.volumeUp;
    }

    function adjustVolume(delta) {
        const next = Math.max(0, Math.min(1, Audio.sinkVolume + delta));
        Audio.setSinkVolume(next);
        ShellState.showOsd("volume", Math.round(next * 100), next <= 0.001);
    }

    function toggleMute() {
        Audio.toggleSinkMute();
        ShellState.showOsd("volume", Math.round(Audio.sinkVolume * 100), !Audio.sinkMuted);
    }

    function togglePanel(name) {
        ShellState.togglePanel(name, root.monitorName);
    }

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Theme.barHeight + Theme.barMargin * 2
    color: "transparent"
    visible: !ShellState.barHidden
    WlrLayershell.namespace: "quickshell-bar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.exclusiveZone: ShellState.barHidden ? 0 : implicitHeight

    mask: Region {
        Region {
            item: leftIsland
        }
        Region {
            item: centerIsland
        }
        Region {
            item: rightIsland
        }
    }

    // Contenedor de las islas.
    Item {
        anchors.fill: parent

        // ============================ ISLA IZQUIERDA ============================
        Rectangle {
            id: leftIsland
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.top: parent.top
            anchors.topMargin: Theme.barMargin
            height: root.islandHeight
            width: leftRow.implicitWidth + 10
            radius: 11
            color: "transparent"
            border.width: 1
            border.color: Theme.lineStrong

            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.barTop }
                GradientStop { position: 1.0; color: Theme.barBottom }
            }

            Rectangle {
                x: 1
                y: 0
                width: parent.width - 2
                height: 1
                color: Theme.alpha(Theme.fg, 0.05)
            }

            Row {
                id: leftRow
                anchors.centerIn: parent
                spacing: 3

                // Lanzador (Fuzzel)
                Rectangle {
                    id: launcherBtn
                    anchors.verticalCenter: parent.verticalCenter
                    width: 27
                    height: 27
                    radius: Theme.radiusControl
                    color: launcherMouse.containsMouse ? Theme.accentHover : Theme.accent
                    scale: launcherMouse.pressed ? 0.93 : 1

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: Icons.apps
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        color: Theme.accentFg
                    }

                    MouseArea {
                        id: launcherMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached([Theme.home + "/.local/bin/app-launcher"])
                    }
                }

                // Reloj + fecha (abre el calendario)
                Rectangle {
                    id: clockBtn
                    anchors.verticalCenter: parent.verticalCenter
                    width: clockCol.implicitWidth + 14
                    height: 28
                    radius: Theme.radiusChip
                    color: clockMouse.containsMouse ? Theme.hover : "transparent"

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                    Column {
                        id: clockCol
                        anchors.centerIn: parent
                        spacing: -2

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatDateTime(root.now, "HH:mm")
                            font.family: Theme.fontSans
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: Theme.fg
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.dateLabel()
                            font.family: Theme.fontSans
                            font.pixelSize: 9
                            font.letterSpacing: 0.2
                            color: Theme.muted
                        }
                    }

                    MouseArea {
                        id: clockMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.togglePanel("calendar")
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 14
                    color: Theme.line
                }

                // Métricas del sistema (abre el monitor del sistema)
                Rectangle {
                    id: sysChip
                    anchors.verticalCenter: parent.verticalCenter
                    width: sysRow.implicitWidth + 14
                    height: 28
                    radius: Theme.radiusChip
                    color: sysMouse.containsMouse ? Theme.hover : "transparent"

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                    Row {
                        id: sysRow
                        anchors.centerIn: parent
                        spacing: 9

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 3

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Icons.temp
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                color: root.tempColor
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: (SystemInfo.temp > 0 ? SystemInfo.temp : "--") + "°"
                                font.family: Theme.fontSans
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                color: Theme.fgDim
                            }
                        }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 3

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Icons.cpu
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                color: Theme.secondary
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Math.round(SystemInfo.cpu) + "%"
                                font.family: Theme.fontSans
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                color: Theme.fgDim
                            }
                        }

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 3

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Icons.ram
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                color: Theme.tertiary
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Math.round(SystemInfo.ram) + "%"
                                font.family: Theme.fontSans
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                color: Theme.fgDim
                            }
                        }
                    }

                    // Micro-barra de CPU: 1,5 px, sin protagonismo.
                    Rectangle {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 8
                        anchors.bottomMargin: 3
                        width: Math.max(0, (parent.width - 16) * Math.max(0, Math.min(1, SystemInfo.cpu / 100)))
                        height: 1.5
                        radius: 0.75
                        color: Theme.alpha(Theme.accent, 0.85)

                        Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                    }

                    MouseArea {
                        id: sysMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.togglePanel("system")
                    }
                }
            }
        }

        // ============================= ISLA CENTRAL =============================
        Rectangle {
            id: centerIsland
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Theme.barMargin
            height: root.islandHeight
            width: Math.min(centerRow.implicitWidth + 12, Math.max(0, parent.width - leftIsland.width - rightIsland.width - 44))
            radius: 11
            color: "transparent"
            border.width: 1
            border.color: Theme.lineStrong
            clip: true

            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.barTop }
                GradientStop { position: 1.0; color: Theme.barBottom }
            }

            Rectangle {
                x: 1
                y: 0
                width: parent.width - 2
                height: 1
                color: Theme.alpha(Theme.fg, 0.05)
            }

            Row {
                id: centerRow
                anchors.centerIn: parent
                spacing: 8

                // Workspaces 1..10
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Repeater {
                        model: 10

                        delegate: Item {
                            id: wsCell
                            required property int index
                            readonly property int wsId: index + 1
                            readonly property bool active: root.activeWorkspaceId() === wsId
                            readonly property bool occupied: root.workspaceOccupied(wsId)
                            property bool hovered: false
                            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                            width: wsCell.active ? 24 : (wsCell.occupied ? 22 : 10)
                            height: 24

                            Behavior on width { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }

                            Rectangle {
                                id: wsPill
                                anchors.centerIn: parent
                                width: wsCell.active || wsCell.occupied ? (wsCell.active ? 24 : 22) : (wsCell.hovered ? 10 : 4)
                                height: wsCell.active || wsCell.occupied ? 24 : (wsCell.hovered ? 10 : 4)
                                radius: wsCell.active || wsCell.occupied ? 6 : 2
                                color: wsCell.active ? Theme.accent
                                    : (wsCell.hovered ? Theme.alpha(Theme.accent, 0.16)
                                        : (wsCell.occupied ? Theme.hoverStrong : Theme.alpha(Theme.fg, 0.22)))
                                border.width: wsCell.occupied && !wsCell.active ? 1 : 0
                                border.color: wsCell.hovered ? Theme.accentBorder : Theme.line

                                Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                                Behavior on width { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
                                Behavior on height { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
                                Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }

                                Text {
                                    anchors.centerIn: parent
                                    visible: wsCell.active || wsCell.occupied
                                    text: String(wsCell.wsId)
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    font.weight: wsCell.active ? Font.Bold : Font.Medium
                                    color: wsCell.active ? Theme.accentFg
                                        : (wsCell.hovered ? Theme.fg : Theme.alpha(Theme.fg, 0.68))
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -2
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: wsCell.hovered = true
                                onExited: wsCell.hovered = false
                                onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsCell.wsId + " })")
                            }
                        }
                    }
                }

                // Separador + ventana activa (solo si hay título y espacio)
                Rectangle {
                    visible: !root.compact && root.windowTitle !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: visible ? 1 : 0
                    height: 14
                    color: Theme.line
                }

                Row {
                    visible: !root.compact && root.windowTitle !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 2
                        height: 11
                        radius: 1
                        color: Theme.accent
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, 200)
                        text: root.windowTitle
                        elide: Text.ElideRight
                        font.family: Theme.fontSans
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: Theme.fgDim
                    }
                }
            }
        }

        // ============================ ISLA DERECHA =============================
        Rectangle {
            id: rightIsland
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.top: parent.top
            anchors.topMargin: Theme.barMargin
            height: root.islandHeight
            width: rightRow.implicitWidth + 10
            radius: 11
            color: "transparent"
            border.width: 1
            border.color: Theme.lineStrong

            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.barTop }
                GradientStop { position: 1.0; color: Theme.barBottom }
            }

            Rectangle {
                x: 1
                y: 0
                width: parent.width - 2
                height: 1
                color: Theme.alpha(Theme.fg, 0.05)
            }

            Row {
                id: rightRow
                anchors.centerIn: parent
                spacing: 2

                // Media (mini reproductor con ecualizador)
                Rectangle {
                    visible: Media.hasPlayer
                    anchors.verticalCenter: parent.verticalCenter
                    width: visible ? mediaRow.implicitWidth + 12 : 0
                    height: 28
                    radius: Theme.radiusChip
                    color: mediaMouse.containsMouse ? Theme.hover : "transparent"

                    Behavior on color { ColorAnimation { duration: Theme.motionFast } }

                    Row {
                        id: mediaRow
                        anchors.centerIn: parent
                        spacing: 5

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Media.playing ? Icons.pause : Icons.play
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            color: Theme.accent
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, 92)
                            text: Media.title !== "" ? Media.title : Media.identity
                            elide: Text.ElideRight
                            font.family: Theme.fontSans
                            font.pixelSize: 10
                            color: Theme.fgDim
                        }

                        Row {
                            visible: Media.playing
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            height: 11

                            Repeater {
                                model: 3

                                delegate: Item {
                                    id: eqCell
                                    required property int index
                                    readonly property int peak: [7, 11, 6][index]
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 2
                                    height: 11

                                    Rectangle {
                                        id: eqBar
                                        anchors.bottom: parent.bottom
                                        width: 2
                                        radius: 1
                                        color: Theme.accent
                                        height: 3

                                        SequentialAnimation on height {
                                            running: Media.playing
                                            loops: Animation.Infinite
                                            NumberAnimation {
                                                from: 2
                                                to: eqCell.peak
                                                duration: 260 + eqCell.index * 110
                                                easing.type: Easing.InOutSine
                                            }
                                            NumberAnimation {
                                                from: eqCell.peak
                                                to: 2
                                                duration: 260 + eqCell.index * 110
                                                easing.type: Easing.InOutSine
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: mediaMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: event => {
                            if (event.button === Qt.LeftButton)
                                Media.toggle();
                            else if (event.button === Qt.RightButton)
                                root.togglePanel("media");
                            else
                                Media.next();
                        }
                        onWheel: event => {
                            if (event.angleDelta.y > 0)
                                Media.next();
                            else
                                Media.previous();
                        }
                    }
                }

                // Bandeja de sistema
                Row {
                    visible: trayRepeater.count > 0
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Repeater {
                        id: trayRepeater
                        model: SystemTray.items

                        delegate: Item {
                            id: trayBtn
                            required property SystemTrayItem modelData
                            width: 24
                            height: 28

                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.radiusChip
                                color: trayMouse.containsMouse ? Theme.hover : "transparent"
                                Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                            }

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 15
                                source: trayBtn.modelData.icon
                            }

                            MouseArea {
                                id: trayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: event => {
                                    const item = trayBtn.modelData;
                                    if (!item)
                                        return;
                                    if (item.hasMenu && (event.button === Qt.LeftButton || event.button === Qt.RightButton)) {
                                        const p = trayBtn.mapToItem(root.contentItem, 0, 0);
                                        item.display(root, Math.round(p.x), Math.round(trayBtn.height + 2));
                                    } else if (event.button === Qt.MiddleButton) {
                                        item.secondaryActivate();
                                    } else {
                                        item.activate();
                                    }
                                }
                                onWheel: event => {
                                    const item = trayBtn.modelData;
                                    if (item)
                                        item.scroll(event.angleDelta.y > 0 ? 1 : -1, false);
                                }
                            }
                        }
                    }
                }

                // Red
                BarButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: root.netState.wired ? Icons.wired
                        : (root.netState.wifi ? Icons.wifi : Icons.networkOff)
                    iconSize: 12
                    tint: (root.netState.wired || root.netState.wifi) ? Theme.fgDim : Theme.muted
                    active: ShellState.panel === "control"
                    accentOnActive: false
                    onClicked: root.togglePanel("control")
                }

                // Volumen
                BarButton {
                    id: volumeBtn
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: root.volumeGlyph()
                    iconSize: 12
                    tint: Audio.sinkMuted ? Theme.muted : Theme.fgDim
                    label: root.compact ? "" : Math.round(Audio.sinkVolume * 100) + "%"
                    fontSize: 10
                    active: ShellState.panel === "control"
                    accentOnActive: false
                    onClicked: root.togglePanel("control")
                    onRightClicked: root.toggleMute()
                    onWheel: delta => root.adjustVolume(delta > 0 ? 0.05 : -0.05)
                }

                // Notificaciones
                Item {
                    id: notifBtn
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    height: 28

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusChip
                        color: notifMouse.containsMouse ? Theme.hover : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.motionFast } }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: Notifications.dnd ? Icons.bellOff : Icons.bell
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        color: Notifications.dnd ? Theme.muted : Theme.fgDim
                    }

                    // Indicador de notificaciones en el historial
                    Rectangle {
                        id: badge
                        visible: Notifications.count > 0 && !Notifications.dnd
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.rightMargin: 1
                        anchors.topMargin: 1
                        width: Math.max(13, badgeText.implicitWidth + 6)
                        height: 13
                        radius: 4
                        color: Theme.accent
                        border.width: 1
                        border.color: Theme.bg

                        Text {
                            id: badgeText
                            anchors.centerIn: parent
                            text: Notifications.count > 99 ? "99+" : String(Notifications.count)
                            font.family: Theme.fontSans
                            font.pixelSize: 8
                            font.weight: Font.Bold
                            color: Theme.accentFg
                        }
                    }

                    SequentialAnimation {
                        id: badgePop
                        NumberAnimation { target: badge; property: "scale"; to: 1.22; duration: 100; easing.type: Easing.OutCubic }
                        NumberAnimation { target: badge; property: "scale"; to: 1.0; duration: 170; easing.type: Easing.OutCubic }
                    }

                    Connections {
                        target: Notifications
                        function onCountChanged() {
                            if (Notifications.count > 0)
                                badgePop.restart();
                        }
                    }

                    MouseArea {
                        id: notifMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: event => {
                            if (event.button === Qt.RightButton)
                                Notifications.toggleDnd();
                            else
                                root.togglePanel("notifications");
                        }
                    }
                }

                // Sesión / apagado
                BarButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: Icons.power
                    iconSize: 13
                    tint: Theme.muted
                    hoverColor: Theme.errorSoft
                    active: ShellState.panel === "session"
                    accentOnActive: false
                    onClicked: root.togglePanel("session")
                }
            }
        }
    }
}

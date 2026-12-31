import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services
import qs.components

// Toasts de notificaciones: aparecen arriba a la derecha del monitor enfocado.
PanelWindow {
    id: root

    property var modelData: null
    screen: modelData

    readonly property string monitorName: {
        const hm = Hyprland.monitorFor(screen);
        return hm && hm.name ? String(hm.name) : String(screen?.name ?? "");
    }
    readonly property bool isFocused: String(Hyprland.focusedMonitor?.name ?? "") === root.monitorName
    readonly property bool shown: Notifications.hasPopups && root.isFocused

    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.barHeight + Theme.barMargin * 2 + 8
        right: 0
    }
    implicitWidth: 384
    implicitHeight: col.implicitHeight + 12
    color: "transparent"
    visible: root.shown
    WlrLayershell.namespace: "quickshell-toast"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.exclusiveZone: 0

    mask: Region {
        item: col
    }

    Column {
        id: col
        x: 6
        y: 6
        width: 372
        spacing: 6

        Repeater {
            model: Notifications.popups

            delegate: Rectangle {
                id: toast
                required property var modelData
                readonly property bool hasIcon: String(modelData.iconSource || "") !== ""
                readonly property bool actionsVisible: (modelData.actions || []).length > 0
                readonly property bool critical: String(modelData.urgency) === "2"
                readonly property color accentColor: toast.critical ? Theme.error : Theme.accent
                readonly property int timeoutMs: Number(modelData.timeout) || 0

                width: col.width
                height: toastCol.implicitHeight + (toast.actionsVisible ? 36 : 0) + 22
                radius: 10
                color: "transparent"
                border.width: 1
                border.color: toast.critical ? Theme.errorBorder : Theme.lineStrong
                opacity: 0

                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.alpha(Theme.surfaceAlt, 0.975) }
                    GradientStop { position: 1.0; color: Theme.alpha(Theme.bg, 0.985) }
                }

                transform: Translate {
                    id: toastSlide
                    x: 0
                }

                ParallelAnimation {
                    id: introAnim
                    NumberAnimation {
                        target: toastSlide
                        property: "x"
                        from: 18
                        to: 0
                        duration: Theme.motionSlow
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: toast
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: Theme.motion
                        easing.type: Easing.OutCubic
                    }
                }

                Component.onCompleted: {
                    toastSlide.x = 18;
                    introAnim.start();
                }

                Timer {
                    interval: Math.max(100, toast.timeoutMs)
                    running: toast.timeoutMs > 0
                    onTriggered: Notifications.expirePopup(toast.modelData.pid)
                }

                // Clic en el cuerpo: abrir historial (sin descartar la notificación)
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Notifications.dismissPopup(toast.modelData.pid, false);
                        ShellState.openPanel("notifications", root.monitorName);
                    }
                }

                // Rail lateral de acento / urgencia.
                Rectangle {
                    x: 0
                    y: 10
                    width: 2
                    height: Math.max(8, parent.height - 20)
                    radius: 1
                    color: toast.accentColor
                    opacity: 0.9
                }

                Item {
                    id: iconBox
                    x: 15
                    y: 11
                    width: 30
                    height: 30

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusChip
                        color: toast.critical ? Theme.errorSoft : Theme.accentSoftBg
                        border.width: 1
                        border.color: toast.critical ? Theme.errorBorder : Theme.alpha(Theme.accent, 0.24)
                    }
                    Image {
                        visible: toast.hasIcon
                        anchors.fill: parent
                        anchors.margins: 5
                        source: toast.hasIcon ? toast.modelData.iconSource : ""
                        sourceSize.width: 40
                        sourceSize.height: 40
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        cache: false
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !toast.hasIcon
                        text: toast.critical ? Icons.warning : Icons.bell
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        color: toast.accentColor
                    }
                }

                Column {
                    id: toastCol
                    x: 56
                    y: 11
                    width: toast.width - 56 - 32
                    spacing: 2

                    Text {
                        width: parent.width
                        text: String(toast.modelData.appName || "").toUpperCase()
                        visible: text !== ""
                        elide: Text.ElideRight
                        font.family: Theme.fontMono
                        font.pixelSize: 8
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.9
                        color: Theme.muted
                    }
                    Text {
                        width: parent.width
                        text: String(toast.modelData.summary || "")
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }
                    Text {
                        visible: String(toast.modelData.body || "") !== ""
                        width: parent.width
                        text: String(toast.modelData.body || "")
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                        font.family: Theme.fontSans
                        font.pixelSize: 10
                        color: Theme.fgDim
                    }
                }

                Flow {
                    visible: toast.actionsVisible
                    x: 56
                    y: toastCol.y + toastCol.implicitHeight + 7
                    width: toast.width - 56 - 16
                    height: toast.actionsVisible ? 26 : 0
                    spacing: 5

                    Repeater {
                        model: toast.modelData.actions || []

                        delegate: TextButton {
                            required property var modelData
                            compact: true
                            outlined: true
                            active: modelData.isDefault === true
                            label: String(modelData.text || I18n.t("Acción"))
                            onClicked: {
                                Notifications.invokeAction(toast.modelData.id, modelData.identifier);
                                Notifications.dismissPopup(toast.modelData.pid, true);
                            }
                        }
                    }
                }

                IconButton {
                    anchors.right: parent.right
                    anchors.rightMargin: 5
                    anchors.top: parent.top
                    anchors.topMargin: 5
                    glyph: Icons.close
                    size: 22
                    iconSize: 8
                    tint: Theme.faint
                    onClicked: Notifications.dismissPopup(toast.modelData.pid, true)
                }

                // Barra de tiempo restante del toast.
                Rectangle {
                    id: progressTrack
                    visible: toast.timeoutMs > 0
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 15
                    anchors.rightMargin: 15
                    anchors.bottomMargin: 5
                    height: 1.5
                    radius: 0.75
                    color: Theme.track

                    Rectangle {
                        width: progressTrack.width
                        height: parent.height
                        radius: 0.75
                        color: Theme.alpha(toast.accentColor, 0.85)

                        NumberAnimation on width {
                            from: progressTrack.width
                            to: 0
                            duration: Math.max(100, toast.timeoutMs)
                            running: toast.timeoutMs > 0
                            loops: 1
                        }
                    }
                }
            }
        }
    }
}

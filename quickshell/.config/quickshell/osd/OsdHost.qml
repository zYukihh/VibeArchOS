import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services

// OSD de volumen, micrófono y brillo (una ventana overlay por monitor, solo
// visible en el monitor enfocado mientras hay un OSD activo).
PanelWindow {
    id: root

    property var modelData: null
    screen: modelData

    readonly property string monitorName: {
        const hm = Hyprland.monitorFor(screen);
        return hm && hm.name ? String(hm.name) : String(screen?.name ?? "");
    }
    readonly property bool isFocused: String(Hyprland.focusedMonitor?.name ?? "") === root.monitorName
    readonly property bool shown: ShellState.osdKind !== "" && root.isFocused

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    color: "transparent"
    visible: root.shown
    WlrLayershell.namespace: "quickshell-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.exclusiveZone: 0

    mask: Region {
        item: root.shown ? pill : null
    }

    Connections {
        target: ShellState
        function onOsdSeqChanged() {
            if (root.shown) {
                pill.scale = 0.96;
                pill.opacity = 0;
                popAnim.restart();
            }
        }
    }

    ParallelAnimation {
        id: popAnim
        NumberAnimation {
            target: pill
            property: "scale"
            from: 0.96
            to: 1
            duration: Theme.motion
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: pill
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.motionFast
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 76
        width: 304
        height: 60
        radius: 10
        color: "transparent"
        border.width: 1
        border.color: Theme.lineStrong
        scale: 1

        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.alpha(Theme.surfaceAlt, 0.975) }
            GradientStop { position: 1.0; color: Theme.alpha(Theme.bg, 0.985) }
        }

        readonly property bool isBrightness: ShellState.osdKind === "brightness"
        readonly property bool isMic: ShellState.osdKind === "mic"
        readonly property bool muted: ShellState.osdMuted
        readonly property int value: Math.round(Math.max(0, Math.min(100, ShellState.osdValue)))
        readonly property string glyph: isBrightness ? Icons.brightness
            : (isMic ? (muted ? Icons.micOff : Icons.mic)
                : (muted || value <= 0 ? Icons.volumeOff : (value < 50 ? Icons.volumeDown : Icons.volumeUp)))
        readonly property string title: isBrightness ? I18n.t("BRILLO") : (isMic ? I18n.t("MICRÓFONO") : I18n.t("VOLUMEN"))
        readonly property color accentColor: isBrightness ? Theme.warning : (isMic ? Theme.secondary : Theme.accent)
        readonly property color fillColor: pill.muted && !pill.isBrightness ? Theme.muted : pill.accentColor

        Rectangle {
            id: glyphBox
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 36
            height: 36
            radius: Theme.radiusTile
            color: Theme.alpha(pill.accentColor, pill.muted && !pill.isBrightness ? 0.08 : 0.12)
            border.width: 1
            border.color: Theme.alpha(pill.accentColor, 0.32)

            Text {
                anchors.centerIn: parent
                text: pill.glyph
                font.family: Theme.fontMono
                font.pixelSize: 14
                color: pill.muted && !pill.isBrightness ? Theme.muted : pill.accentColor
            }
        }

        Column {
            anchors.left: glyphBox.right
            anchors.leftMargin: 11
            anchors.right: parent.right
            anchors.rightMargin: 13
            anchors.verticalCenter: parent.verticalCenter
            spacing: 7

            Item {
                width: parent.width
                height: 16

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: pill.title
                    font.family: Theme.fontMono
                    font.pixelSize: 8
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.0
                    color: Theme.faint
                }

                Rectangle {
                    visible: pill.muted && !pill.isBrightness
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: muteLabel.implicitWidth + 12
                    height: 16
                    radius: Theme.radiusChip
                    color: Theme.alpha(Theme.muted, 0.12)
                    border.width: 1
                    border.color: Theme.alpha(Theme.muted, 0.22)

                    Text {
                        id: muteLabel
                        anchors.centerIn: parent
                        text: I18n.t("SILENCIO")
                        font.family: Theme.fontMono
                        font.pixelSize: 7
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.6
                        color: Theme.muted
                    }
                }

                Text {
                    visible: !pill.muted || pill.isBrightness
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: pill.value + "%"
                    font.family: Theme.fontSans
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: Theme.fg
                }
            }

            Rectangle {
                width: parent.width
                height: 3
                radius: 1.5
                color: Theme.track

                Rectangle {
                    width: Math.max(0, Math.min(parent.width, parent.width * (pill.value / 100)))
                    height: parent.height
                    radius: 1.5
                    visible: width > 0.5
                    color: pill.fillColor
                    opacity: pill.muted && !pill.isBrightness ? 0.5 : 1

                    Behavior on width { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}

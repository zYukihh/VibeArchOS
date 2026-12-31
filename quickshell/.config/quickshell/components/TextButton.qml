import QtQuick
import qs.services

// Botón de texto plano y contenido: acento sólido cuando está activo,
// contorno hairline cuando es outlined y hover discreto.
Rectangle {
    id: root

    property string glyph: ""
    property string label: ""
    property bool active: false
    property bool danger: false
    property bool compact: false
    property bool outlined: false
    signal clicked()

    readonly property bool hovered: mouse.containsMouse && root.enabled
    readonly property color fgColor: root.active ? Theme.accentFg
        : (root.danger ? Theme.error : (root.hovered ? Theme.fg : Theme.fgDim))

    implicitWidth: content.implicitWidth + (root.compact ? 18 : 24)
    implicitHeight: root.compact ? 26 : 32
    radius: Theme.radiusControl
    color: root.active ? (root.hovered ? Theme.accentHover : Theme.accent)
        : (root.hovered ? (root.outlined ? Theme.alpha(Theme.accent, 0.08) : Theme.hover) : "transparent")
    border.width: root.active ? 0 : 1
    border.color: root.hovered
        ? Theme.alpha(root.danger ? Theme.error : Theme.accent, 0.50)
        : Theme.line
    opacity: root.enabled ? 1 : 0.42
    scale: mouse.pressed && root.enabled ? 0.975 : 1

    Behavior on color { ColorAnimation { duration: Theme.motionFast } }
    Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: root.glyph !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            font.family: Theme.fontMono
            font.pixelSize: root.compact ? 10 : 11
            color: root.active ? Theme.accentFg : (root.danger ? Theme.error : (root.hovered ? Theme.accent : Theme.muted))

            Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        }

        Text {
            visible: root.label !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.family: Theme.fontSans
            font.pixelSize: root.compact ? 10 : 11
            font.weight: Font.Medium
            font.letterSpacing: 0.1
            color: root.fgColor

            Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

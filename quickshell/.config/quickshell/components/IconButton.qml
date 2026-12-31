import QtQuick
import qs.services

// Botón de icono cuadrado, compacto y con estados hover/active claros.
Rectangle {
    id: root

    property string glyph: ""
    property int size: 28
    property int iconSize: 13
    property bool active: false
    property bool danger: false
    property bool showHover: true
    property color tint: Theme.muted
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: Theme.radiusControl
    color: root.active ? Theme.accent
        : (mouse.containsMouse && root.showHover && root.enabled ? Theme.hoverStrong : "transparent")
    opacity: root.enabled ? 1 : 0.36
    scale: mouse.pressed && root.enabled ? 0.94 : 1

    Behavior on color { ColorAnimation { duration: Theme.motionFast } }
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

    Text {
        anchors.centerIn: parent
        text: root.glyph
        font.family: Theme.fontMono
        font.pixelSize: root.iconSize
        color: root.active ? Theme.accentFg
            : (root.danger ? Theme.error : (mouse.containsMouse && root.enabled ? Theme.fg : root.tint))

        Behavior on color { ColorAnimation { duration: Theme.motionFast } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

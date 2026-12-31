import QtQuick
import qs.services

// Botón de barra: icono + etiqueta opcional, altura fija 28 y hover sutil.
Item {
    id: root

    property string glyph: ""
    property string label: ""
    property bool active: false
    property color tint: Theme.fgDim
    property color hoverColor: Theme.hover
    property int iconSize: 13
    property int fontSize: 11
    property bool bold: false
    property bool accentOnActive: true
    signal clicked()
    signal rightClicked()
    signal wheel(int delta)

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 28
    scale: mouse.pressed ? 0.96 : 1

    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusChip
        color: root.active && root.accentOnActive ? Theme.accent
            : (mouse.containsMouse ? root.hoverColor : "transparent")

        Behavior on color { ColorAnimation { duration: Theme.motionFast } }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Text {
            visible: root.glyph !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.glyph
            font.family: Theme.fontMono
            font.pixelSize: root.iconSize
            color: root.active && root.accentOnActive ? Theme.accentFg
                : (root.active ? Theme.accent : (mouse.containsMouse ? Theme.fg : root.tint))

            Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        }

        Text {
            visible: root.label !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.family: Theme.fontSans
            font.pixelSize: root.fontSize
            font.weight: root.bold ? Font.DemiBold : Font.Medium
            color: root.active && root.accentOnActive ? Theme.accentFg : (mouse.containsMouse ? Theme.fg : root.tint)

            Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.RightButton)
                root.rightClicked();
            else
                root.clicked();
        }
        onWheel: event => root.wheel(event.angleDelta.y > 0 ? 1 : -1)
    }
}

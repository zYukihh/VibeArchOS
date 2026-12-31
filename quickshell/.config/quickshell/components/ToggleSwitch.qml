import QtQuick
import qs.services

Rectangle {
    id: root

    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 34
    implicitHeight: 19
    radius: 9.5
    color: root.checked ? Theme.accent : Theme.track
    border.width: 1
    border.color: root.checked ? "transparent" : Theme.line
    opacity: root.enabled ? 1 : 0.4

    Behavior on color { ColorAnimation { duration: Theme.motion } }

    Rectangle {
        width: 13
        height: 13
        radius: 6.5
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? parent.width - width - 3 : 3
        color: root.checked ? Theme.accentFg : Theme.fgDim
        scale: mouse.pressed ? 0.9 : 1

        Behavior on x { NumberAnimation { duration: Theme.motion; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        Behavior on scale { NumberAnimation { duration: 90 } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}

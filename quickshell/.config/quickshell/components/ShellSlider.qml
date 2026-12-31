import QtQuick
import QtQuick.Controls
import qs.services

Slider {
    id: control

    property real boundValue: 0
    property color accentColor: Theme.accent
    signal movedTo(real value)

    from: 0
    to: 1
    stepSize: 0.01
    value: 0
    implicitHeight: 26
    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0

    // Mientras se arrastra manda el slider; al soltar vuelve a mandar el valor real.
    Binding {
        target: control
        property: "value"
        value: control.boundValue
        when: !control.pressed
        restoreMode: Binding.RestoreBindingOrValue
    }

    onMoved: control.movedTo(control.value)

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        width: control.availableWidth
        height: 4
        radius: 2
        color: Theme.track

        Rectangle {
            width: Math.max(0, Math.min(parent.width, control.visualPosition * parent.width))
            height: parent.height
            radius: 2
            visible: width > 0.5
            color: control.accentColor
            opacity: control.enabled ? 1 : 0.45

            Behavior on color { ColorAnimation { duration: Theme.motionFast } }
        }
    }

    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + (control.availableHeight - height) / 2
        width: 12
        height: 12
        radius: 6
        color: control.enabled ? Theme.fg : Theme.muted
        border.width: 2
        border.color: control.enabled ? control.accentColor : Theme.muted
        scale: control.pressed ? 1.22 : (control.hovered ? 1.12 : 1.0)

        Behavior on scale { NumberAnimation { duration: Theme.motionFast; easing.type: Easing.OutCubic } }
        Behavior on border.color { ColorAnimation { duration: Theme.motionFast } }
    }
}

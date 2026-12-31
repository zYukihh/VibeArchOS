import QtQuick
import qs.services

// Tarjeta base de los paneles: superficie casi opaca con degradado tonal,
// borde hairline, sin esquinas excesivas. Bloquea clics al fondo y cierra
// con Esc.
Rectangle {
    id: root

    default property alias contentData: col.data
    property int padding: 20
    property alias spacing: col.spacing

    implicitWidth: 420
    implicitHeight: col.implicitHeight + padding * 2
    radius: Theme.radiusCard
    color: "transparent"
    border.width: 1
    border.color: Theme.lineStrong

    gradient: Gradient {
        GradientStop { position: 0.0; color: Theme.panelTop }
        GradientStop { position: 1.0; color: Theme.panelBottom }
    }

    // Filo superior interior muy sutil: luz de superficie, no un adorno.
    Rectangle {
        x: 1
        y: 0
        width: parent.width - 2
        height: 1
        color: Theme.alpha(Theme.fg, 0.055)
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: mouse => mouse.accepted = true
    }

    // Esc cierra el panel salvo que el hijo enfocado ya lo haya gestionado.
    Keys.onEscapePressed: event => {
        ShellState.closePanel();
        event.accepted = true;
    }

    Column {
        id: col
        x: root.padding
        y: root.padding
        width: root.width - root.padding * 2
        spacing: 12
    }
}

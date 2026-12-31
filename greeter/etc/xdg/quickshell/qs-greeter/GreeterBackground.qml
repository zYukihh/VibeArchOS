import QtQuick
import Quickshell

// Fondo del greeter: imagen sincronizada del escritorio (o degradado oscuro
// de reserva) + viñeta y halos con el acento del tema pintados en Canvas.
Item {
    id: root

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.darker(Theme.bg, 1.45) }
            GradientStop { position: 0.55; color: Theme.bg }
            GradientStop { position: 1.0; color: "#050308" }
        }
    }

    Image {
        id: bgImage
        anchors.fill: parent
        source: Theme.backgroundSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        smooth: true
        visible: status === Image.Ready
    }

    Canvas {
        id: overlay
        anchors.fill: parent
        antialiasing: true
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Component.onCompleted: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            const w = width;
            const h = height;
            if (w <= 0 || h <= 0)
                return;

            function rgba(c, a) {
                return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")";
            }

            ctx.clearRect(0, 0, w, h);

            // Oscurecido suave (arriba/abajo) para que el reloj y la tarjeta se lean bien.
            const shade = ctx.createLinearGradient(0, 0, 0, h);
            shade.addColorStop(0.0, "rgba(5,3,8,0.42)");
            shade.addColorStop(0.28, "rgba(5,3,8,0.10)");
            shade.addColorStop(0.68, "rgba(5,3,8,0.16)");
            shade.addColorStop(1.0, "rgba(5,3,8,0.70)");
            ctx.fillStyle = shade;
            ctx.fillRect(0, 0, w, h);

            const maxSide = Math.max(w, h);

            // Halo de acento abajo a la izquierda.
            const glowA = ctx.createRadialGradient(w * 0.10, h * 1.02, 0, w * 0.10, h * 1.02, maxSide * 0.62);
            glowA.addColorStop(0.0, rgba(Theme.accent, 0.30));
            glowA.addColorStop(0.55, rgba(Theme.accent, 0.07));
            glowA.addColorStop(1.0, rgba(Theme.accent, 0.0));
            ctx.fillStyle = glowA;
            ctx.fillRect(0, 0, w, h);

            // Halo secundario arriba a la derecha.
            const glowB = ctx.createRadialGradient(w * 0.92, h * -0.05, 0, w * 0.92, h * -0.05, maxSide * 0.52);
            glowB.addColorStop(0.0, rgba(Theme.secondary, 0.22));
            glowB.addColorStop(0.6, rgba(Theme.secondary, 0.05));
            glowB.addColorStop(1.0, rgba(Theme.secondary, 0.0));
            ctx.fillStyle = glowB;
            ctx.fillRect(0, 0, w, h);
        }
    }
}

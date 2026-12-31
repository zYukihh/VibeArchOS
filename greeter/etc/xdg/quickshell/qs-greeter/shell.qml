//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Wayland

// Greeter propio (qs-greeter) para greetd: una superficie a pantalla completa
// por monitor. La tarjeta de inicio de sesión y el teclado viven en el monitor
// principal (el que está en 0,0 o, si no, el primero); el resto muestra fondo
// y reloj.
ShellRoot {
    id: shellRoot

    readonly property string primaryName: {
        const list = Quickshell.screens || [];
        for (let i = 0; i < list.length; i++) {
            const s = list[i];
            if (s && s.x === 0 && s.y === 0)
                return String(s.name || "");
        }
        return (list.length > 0 && list[0]) ? String(list[0].name || "") : "";
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            property var modelData: null
            readonly property bool primary: {
                const me = win.modelData;
                if (!me)
                    return true;
                const name = String(me.name || "");
                if (shellRoot.primaryName !== "")
                    return name === shellRoot.primaryName;
                return true;
            }

            screen: modelData

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }
            color: "transparent"
            WlrLayershell.namespace: "quickshell-greeter"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: win.primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            WlrLayershell.exclusiveZone: 0

            GreeterSurface {
                anchors.fill: parent
                primary: win.primary
                showCard: win.primary
                monitorName: win.modelData && win.modelData.name ? String(win.modelData.name) : ""
            }
        }
    }
}

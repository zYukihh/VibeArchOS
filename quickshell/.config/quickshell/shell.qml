//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.bar
import qs.panels
import qs.notifications
import qs.osd
import qs.lock
import qs.polkit

// Shell propio de Quickshell: barra flotante por monitor, paneles, toasts,
// OSD, portapapeles, bloqueo de sesión y agente polkit.
ShellRoot {
    id: root

    // Directorios de caché que usan FileView y los scripts auxiliares.
    Process {
        id: initDirs
        command: ["bash", "-c", "mkdir -p \"$HOME/.cache/quickshell/clipboard-images\" \"$HOME/.cache/quickshell/wallpaper-thumbs\" \"$HOME/.cache/wallpaper-theme\"; [ -f \"$HOME/.cache/quickshell/notes.json\" ] || printf '[]\\n' > \"$HOME/.cache/quickshell/notes.json\""]
        Component.onCompleted: running = true
    }

    // Una barra por monitor.
    Variants {
        model: Quickshell.screens

        Bar {
        }
    }

    // Ventana de paneles (una por monitor; solo visible en el monitor activo).
    Variants {
        model: Quickshell.screens

        PanelHost {
        }
    }

    // Toasts de notificaciones.
    Variants {
        model: Quickshell.screens

        ToastHost {
        }
    }

    // OSD de volumen / micrófono / brillo.
    Variants {
        model: Quickshell.screens

        OsdHost {
        }
    }

    // Bloqueo de sesión (el compositor crea una superficie por pantalla).
    LockScreen {
        id: lockScreen
    }

    // Agente polkit.
    PolkitAgentWindow {
    }

    // Comandos IPC (qs-msg).
    Ipc {
    }

    Connections {
        target: ShellState
        function onLockRequested() {
            lockScreen.lock();
        }
    }
}

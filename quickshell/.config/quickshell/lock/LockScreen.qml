import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io

// Bloqueo de sesión seguro (ext-session-lock). Captura una imagen de cada
// monitor con grim justo antes de bloquear; el compositor genera una
// WlSessionLockSurface por pantalla con LockSurface dentro.
Scope {
    id: root

    property bool locked: false
    property double lockedAt: 0
    property var bgPaths: ({})
    property int pendingShots: 0

    function lock() {
        if (root.locked)
            return;
        root.captureBackgrounds();
    }

    function engage() {
        shotTimeout.stop();
        root.pendingShots = 0;
        root.lockedAt = Date.now();
        root.locked = true;
    }

    function unlock() {
        root.locked = false;
    }

    function captureBackgrounds() {
        const mons = [];
        const screens = Quickshell.screens || [];
        for (let i = 0; i < screens.length; i++) {
            const hm = Hyprland.monitorFor(screens[i]);
            const name = hm && hm.name ? String(hm.name) : String(screens[i].name || "");
            if (name !== "" && mons.indexOf(name) === -1)
                mons.push(name);
        }
        const paths = {};
        for (let j = 0; j < mons.length; j++) {
            const safe = mons[j].replace(/[^A-Za-z0-9-]/g, "_");
            paths[mons[j]] = "/tmp/qs-lockbg-" + safe + ".png";
        }
        root.bgPaths = paths;
        if (mons.length === 0) {
            root.engage();
            return;
        }
        root.pendingShots = mons.length;
        shotTimeout.restart();
        for (let k = 0; k < mons.length; k++) {
            (function (mon, path) {
                const p = grimComp.createObject(root, {
                    "command": ["grim", "-o", mon, path]
                });
                p.exited.connect(function () {
                    p.destroy();
                    root.pendingShots--;
                    if (root.pendingShots <= 0)
                        root.engage();
                });
                p.running = true;
            })(mons[k], paths[mons[k]]);
        }
    }

    Component {
        id: grimComp
        Process {}
    }

    Timer {
        id: shotTimeout
        interval: 2000
        onTriggered: root.engage()
    }

    WlSessionLock {
        id: sessionLock
        locked: root.locked

        WlSessionLockSurface {
            id: lockSurface
            color: "transparent"

            LockSurface {
                anchors.fill: parent
                lockedAt: root.lockedAt
                active: root.locked
                bgPath: {
                    const hm = Hyprland.monitorFor(lockSurface.screen);
                    const name = hm && hm.name ? String(hm.name) : String(lockSurface.screen?.name ?? "");
                    return root.bgPaths[name] || "";
                }
                onUnlockRequested: root.unlock()
            }
        }
    }
}

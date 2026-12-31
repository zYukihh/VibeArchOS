pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Servidor de notificaciones (org.freedesktop.Notifications) + historial +
// toasts propios. DND solo silencia los toasts; el historial sigue guardándose.
Singleton {
    id: root

    readonly property int maxHistory: 40
    readonly property int maxPopups: 5
    readonly property int normalTimeout: 4500
    readonly property int criticalTimeout: 8000

    property bool dnd: false
    property var popups: []
    property var history: []
    property var _watched: ({})
    property int _seq: 1

    readonly property int count: root.history.length
    readonly property bool hasPopups: root.popups.length > 0

    function liveActions(n) {
        if (!n || !n.actions)
            return [];
        try {
            return Array.from(n.actions.values());
        } catch (e) {
            try {
                return Array.from(n.actions);
            } catch (e2) {
                return [];
            }
        }
    }

    function actionSnapshots(n) {
        const out = [];
        for (const a of root.liveActions(n)) {
            out.push({
                identifier: String(a.identifier || ""),
                text: String(a.text || ""),
                isDefault: String(a.identifier || "") === "default"
            });
        }
        return out;
    }

    function iconSource(n) {
        if (!n)
            return "";
        const candidates = [n.appIcon, n.image];
        for (const raw of candidates) {
            const s = String(raw || "").trim();
            if (s === "")
                continue;
            if (s.startsWith("image://icon/")) {
                const name = s.slice("image://icon/".length).split("?")[0];
                const p = Quickshell.iconPath(name, false);
                if (p)
                    return p.startsWith("file://") || p.startsWith("image://") ? p : "file://" + p;
                continue;
            }
            if (s.startsWith("image://") || s.startsWith("file://") || s.startsWith("qrc:/"))
                return s;
            if (s.startsWith("/"))
                return "file://" + s;
            const p = Quickshell.iconPath(s, false);
            if (p)
                return p.startsWith("file://") || p.startsWith("image://") ? p : "file://" + p;
        }
        return "";
    }

    function timeoutFor(n) {
        if (!n)
            return root.normalTimeout;
        if (n.resident === true)
            return 0;
        const hint = n.expireTimeout;
        if (hint === 0)
            return 0;
        if (hint > 0)
            return hint;
        return n.urgency === NotificationUrgency.Critical ? root.criticalTimeout : root.normalTimeout;
    }

    function addNotification(n) {
        if (!n)
            return;
        try {
            n.tracked = true;
        } catch (e) {}
        root.watchClosed(n);

        const summary = String(n.summary || n.appName || I18n.t("Notificación"));
        const body = String(n.body || "");
        const appName = String(n.appName || "");
        const icon = root.iconSource(n);
        const actions = root.actionSnapshots(n);
        const urgency = n.urgency;
        const time = Date.now();

        const histEntry = {
            id: n.id,
            live: n,
            summary: summary,
            body: body,
            appName: appName,
            iconSource: icon,
            urgency: urgency,
            time: time,
            actions: actions
        };
        root.history = [histEntry].concat(root.history.filter(h => h.id !== n.id)).slice(0, root.maxHistory);

        if (!root.dnd) {
            const popupEntry = {
                pid: root._seq++,
                id: n.id,
                live: n,
                summary: summary,
                body: body,
                appName: appName,
                iconSource: icon,
                urgency: urgency,
                time: time,
                actions: actions,
                timeout: root.timeoutFor(n)
            };
            root.popups = [popupEntry].concat(root.popups.filter(p => p.id !== n.id)).slice(0, root.maxPopups);
        }
    }

    function watchClosed(n) {
        if (!n || root._watched[n.id])
            return;
        const next = Object.assign({}, root._watched);
        next[n.id] = true;
        root._watched = next;
        try {
            n.closed.connect(() => root.removeClosed(n.id));
        } catch (e) {}
    }

    function removeClosed(id) {
        root.popups = root.popups.filter(p => p.id !== id);
        root.history = root.history.filter(h => h.id !== id);
        const next = Object.assign({}, root._watched);
        delete next[id];
        root._watched = next;
    }

    function dismissPopup(pid, dismissDaemon) {
        let target = null;
        for (const p of root.popups) {
            if (p.pid === pid) {
                target = p;
                break;
            }
        }
        root.popups = root.popups.filter(p => p.pid !== pid);
        if (dismissDaemon && target && target.live) {
            try {
                target.live.dismiss();
            } catch (e) {}
        }
    }

    function expirePopup(pid) {
        // Solo se oculta el toast; la notificación sigue en el historial y en el daemon.
        root.popups = root.popups.filter(p => p.pid !== pid);
    }

    function clearPopup(id) {
        root.popups = root.popups.filter(p => p.id !== id);
    }

    function dismissHistory(id) {
        let live = null;
        for (const h of root.history) {
            if (h.id === id) {
                live = h.live;
                break;
            }
        }
        root.popups = root.popups.filter(p => p.id !== id);
        root.history = root.history.filter(h => h.id !== id);
        if (live) {
            try {
                live.dismiss();
            } catch (e) {}
        }
    }

    function clearHistory() {
        const lives = root.history.map(h => h.live).filter(x => x !== null && x !== undefined);
        root.popups = [];
        root.history = [];
        root._watched = ({});
        for (const live of lives) {
            try {
                live.dismiss();
            } catch (e) {}
        }
    }

    function invokeAction(id, identifier) {
        let live = null;
        for (const p of root.popups) {
            if (p.id === id) {
                live = p.live;
                break;
            }
        }
        if (!live) {
            for (const h of root.history) {
                if (h.id === id) {
                    live = h.live;
                    break;
                }
            }
        }
        if (!live)
            return;
        for (const a of root.liveActions(live)) {
            if (String(a.identifier || "") === String(identifier)) {
                try {
                    a.invoke();
                } catch (e) {}
                return;
            }
        }
    }

    function toggleDnd() {
        root.dnd = !root.dnd;
        if (root.dnd)
            root.popups = [];
    }

    NotificationServer {
        id: server
        keepOnReload: false
        bodySupported: true
        bodyMarkupSupported: true
        bodyImagesSupported: true
        imageSupported: true
        actionsSupported: true
        actionIconsSupported: true
        persistenceSupported: false
        onNotification: notification => root.addNotification(notification)
    }
}

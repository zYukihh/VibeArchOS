pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Notas rápidas: lista persistente en ~/.cache/quickshell/notes.json.
// Cada nota: { id, text, updatedAt }.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string notesFile: home + "/.cache/quickshell/notes.json"

    property var notes: []
    property int _seq: 1

    function parse(raw) {
        let list = [];
        try {
            const v = JSON.parse(String(raw || "[]"));
            if (Array.isArray(v))
                list = v.filter(n => n && typeof n === "object");
        } catch (e) {
            list = [];
        }
        root.notes = list;
        let maxId = 0;
        for (const n of list) {
            const id = Number(n.id) || 0;
            if (id > maxId)
                maxId = id;
        }
        root._seq = maxId + 1;
    }

    function persist() {
        const json = JSON.stringify(root.notes);
        file.setText(json);
    }

    function add(text) {
        const clean = String(text || "").trim();
        if (clean === "")
            return;
        const entry = {
            id: root._seq++,
            text: clean,
            updatedAt: Date.now()
        };
        root.notes = [entry].concat(root.notes);
        root.persist();
    }

    function update(id, text) {
        const clean = String(text || "").trim();
        if (clean === "") {
            root.remove(id);
            return;
        }
        root.notes = root.notes.map(n => {
            if (n.id !== id)
                return n;
            return { id: n.id, text: clean, updatedAt: Date.now() };
        });
        root.persist();
    }

    function remove(id) {
        root.notes = root.notes.filter(n => n.id !== id);
        root.persist();
    }

    function clearAll() {
        root.notes = [];
        root.persist();
    }

    function copyNote(note) {
        if (!note)
            return;
        Quickshell.execDetached(["sh", "-c", 'printf %s "$1" | wl-copy', "sh", String(note.text || "")]);
    }

    function timeFor(ms) {
        const d = new Date(Number(ms) || 0);
        if (isNaN(d.getTime()))
            return "";
        return Qt.formatDateTime(d, "dd/MM HH:mm");
    }

    FileView {
        id: file
        path: root.notesFile
        watchChanges: false
        printErrors: false
        onLoaded: root.parse(text())
    }
}

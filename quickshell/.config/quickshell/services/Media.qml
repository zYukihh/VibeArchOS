pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Reproductor MPRIS activo: prioriza el que está sonando y, si no, el primero.
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: {
        const list = root.players;
        if (!list || list.length === 0)
            return null;
        for (const p of list) {
            if (p && p.isPlaying)
                return p;
        }
        return list[0] || null;
    }
    readonly property bool hasPlayer: root.player !== null
    readonly property bool playing: root.player ? root.player.isPlaying === true : false
    readonly property string title: root.player ? String(root.player.trackTitle || root.player.identity || "") : ""
    readonly property string artist: root.player ? String(root.player.trackArtist || "") : ""
    readonly property string album: root.player ? String(root.player.trackAlbum || "") : ""
    readonly property string artUrl: root.player ? String(root.player.trackArtUrl || "") : ""
    readonly property string identity: root.player ? String(root.player.identity || "") : ""

    function toggle() {
        if (root.player && root.player.canTogglePlaying)
            root.player.togglePlaying();
        else if (root.player && root.player.isPlaying)
            root.player.pause();
        else if (root.player)
            root.player.play();
    }

    function next() {
        if (root.player && root.player.canGoNext)
            root.player.next();
    }

    function previous() {
        if (root.player && root.player.canGoPrevious)
            root.player.previous();
    }
}

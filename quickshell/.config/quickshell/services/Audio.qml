pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Audio reactivo vía PipeWire (Quickshell.Services.Pipewire). Los atajos de
// teclado usan ~/.local/bin/volume.sh (wpctl); aquí se reflejan los cambios.
Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real sinkVolume: root.sink && root.sink.audio ? Math.max(0, Math.min(1, root.sink.audio.volume)) : 0
    readonly property bool sinkMuted: root.sink && root.sink.audio ? root.sink.audio.muted : false
    readonly property real sourceVolume: root.source && root.source.audio ? Math.max(0, Math.min(1, root.source.audio.volume)) : 0
    readonly property bool sourceMuted: root.source && root.source.audio ? root.source.audio.muted : false

    function setSinkVolume(v) {
        const s = root.sink;
        if (!s || !s.audio)
            return;
        const next = Math.max(0, Math.min(1, Number(v) || 0));
        s.audio.volume = next;
        if (next > 0)
            s.audio.muted = false;
    }

    function toggleSinkMute() {
        const s = root.sink;
        if (s && s.audio)
            s.audio.muted = !s.audio.muted;
    }

    function setSourceVolume(v) {
        const s = root.source;
        if (!s || !s.audio)
            return;
        const next = Math.max(0, Math.min(1, Number(v) || 0));
        s.audio.volume = next;
        if (next > 0)
            s.audio.muted = false;
    }

    function toggleSourceMute() {
        const s = root.source;
        if (s && s.audio)
            s.audio.muted = !s.audio.muted;
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }
}

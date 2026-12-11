pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

Item {
    id: service

    property int volume: 100
    property bool isMuted: false

    readonly property string icon: {
        if (isMuted || volume === 0) return "󰖁";
        if (volume < 30) return "󰕿";
        if (volume < 70) return "󰖀";
        return "󰕾";
    }

    readonly property string tooltipText: {
        return isMuted ? "Audio silenciado" : ("Volumen: " + volume + "%\n(Rueda del ratón para ajustar, clic para silenciar)");
    }

    function refresh() {
        if (!getProc.running) {
            getProc.running = true;
        }
    }

    function volumeUp() {
        cmdProc.exec("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+");
    }

    function volumeDown() {
        cmdProc.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-");
    }

    function setVolume(pct) {
        var clamped = Math.max(0, Math.min(100, Math.round(pct)));
        service.volume = clamped;
        cmdProc.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + (clamped / 100.0).toFixed(2));
    }

    function toggleMute() {
        cmdProc.exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle");
    }

    Process {
        id: cmdProc
        function exec(c) {
            command = ["sh", "-c", c];
            running = true;
            refreshTimer.restart();
        }
    }

    Timer {
        id: refreshTimer
        interval: 100
        repeat: false
        onTriggered: service.refresh()
    }

    Process {
        id: getProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                var s = line.trim();
                if (!s) return;
                var muted = s.indexOf("[MUTED]") !== -1;
                var m = s.match(/Volume:\s+([0-9.]+)/);
                if (m && m[1]) {
                    var v = Math.round(parseFloat(m[1]) * 100);
                    service.volume = v;
                    service.isMuted = muted;
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: service.refresh()
    }
}

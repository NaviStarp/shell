pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

Item {
    id: service

    property int cpuPercent: 0
    property int ramPercent: 0
    property string ramUsedGB: "0.0"
    property string ramTotalGB: "0"

    readonly property bool cpuAlert: cpuPercent > 80
    readonly property bool ramAlert: ramPercent > 85

    readonly property string cpuIcon: "󰍛"
    readonly property string ramIcon: "󰘚"

    readonly property string tooltipText: {
        return "CPU: " + cpuPercent + "%\nRAM: " + ramUsedGB + " GB / " + ramTotalGB + " GB (" + ramPercent + "%)";
    }

    property real _prevTotal: 0
    property real _prevIdle: 0

    Process {
        id: proc
        command: ["bash", "-c", "read -r _ u n s i w irq sirq st _ < /proc/stat; total=$((u + n + s + i + w + irq + sirq + st)); idle=$((i + w)); read -r total_kb avail_kb < <(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{print t, a}' /proc/meminfo); echo \"$total $idle $total_kb $avail_kb\""]

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                var s = line.trim();
                if (!s) return;
                var parts = s.split(/\s+/);
                if (parts.length >= 4) {
                    var curTotal = parseFloat(parts[0]);
                    var curIdle = parseFloat(parts[1]);
                    var totKb = parseFloat(parts[2]);
                    var availKb = parseFloat(parts[3]);

                    if (service._prevTotal > 0) {
                        var diffTotal = curTotal - service._prevTotal;
                        var diffIdle = curIdle - service._prevIdle;
                        if (diffTotal > 0) {
                            var cpu = Math.round(100 * (1.0 - (diffIdle / diffTotal)));
                            service.cpuPercent = Math.max(0, Math.min(100, cpu));
                        }
                    }
                    service._prevTotal = curTotal;
                    service._prevIdle = curIdle;

                    if (totKb > 0) {
                        var usedKb = totKb - availKb;
                        service.ramPercent = Math.round(100 * (usedKb / totKb));
                        service.ramUsedGB = (usedKb / 1048576).toFixed(1);
                        service.ramTotalGB = (totKb / 1048576).toFixed(0);
                    }
                }
            }
        }
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!proc.running) {
                proc.running = true;
            }
        }
    }
}

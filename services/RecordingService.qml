pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

Item {
    id: service

    // ==========================================
    // SCREEN RECORDER STATE & CONTROLS
    // ==========================================
    property bool isRecording: false
    property int elapsedSeconds: 0
    property string recordingMode: "archivo"
    property int missedChecks: 0

    signal recordingStarted(string mode)
    signal recordingStopped(string path)

    function onExternalStart(mode) {
        service.isRecording = true;
        service.elapsedSeconds = 0;
        service.missedChecks = 0;
        service.recordingMode = mode || "archivo";
        recTimer.restart();
        service.recordingStarted(service.recordingMode);
    }

    function onExternalStop(path) {
        service.isRecording = false;
        recTimer.stop();
        service.elapsedSeconds = 0;
        service.missedChecks = 0;
        service.recordingStopped(path || "");
    }

    Process {
        id: pkillProc
        command: ["pkill", "-SIGINT", "-x", "wl-screenrec"]
    }

    function stopRecording() {
        pkillProc.running = true;
        service.isRecording = false;
        recTimer.stop();
        service.elapsedSeconds = 0;
        service.missedChecks = 0;
    }

    function toggleRecording(mode) {
        if (service.isRecording) {
            service.stopRecording();
        } else {
            SwayService.exec("~/.local/bin/grabador.sh " + (mode || "archivo") + " &");
        }
    }

    // Timer de segundos transcurridos
    Timer {
        id: recTimer
        interval: 1000
        repeat: true
        running: service.isRecording
        onTriggered: service.elapsedSeconds += 1
    }

    // Vigilante en segundo plano para sincronizar estado con wl-screenrec
    Process {
        id: checkProc
        command: ["pgrep", "-x", "wl-screenrec"]

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                if (line.trim().length > 0) {
                    service.missedChecks = 0;
                    if (!service.isRecording) {
                        service.isRecording = true;
                        service.elapsedSeconds = 0;
                        recTimer.restart();
                    }
                }
            }
        }

        onExited: (code, status) => {
            if (code !== 0) {
                service.missedChecks += 1;
                if (service.missedChecks >= 3 && service.isRecording) {
                    service.isRecording = false;
                    recTimer.stop();
                    service.elapsedSeconds = 0;
                }
            } else {
                service.missedChecks = 0;
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: if (!checkProc.running) checkProc.running = true
    }
}

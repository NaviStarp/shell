pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

Item {
    id: service

    property string ipAddress: "Detectando..."
    property string interfaceName: ""
    property string gateway: ""
    property bool isConnected: false
    property bool isWifi: interfaceName.startsWith("wl")

    readonly property string icon: {
        if (!isConnected) return "󰖪";
        if (isWifi) return "󰖩";
        return "󰈀";
    }

    readonly property string tooltipText: {
        if (!isConnected) return "Sin conexión de red";
        var t = "Red: " + (isWifi ? "Wi-Fi" : "Ethernet");
        if (interfaceName) t += " (" + interfaceName + ")";
        if (ipAddress) t += "\nIP: " + ipAddress;
        if (gateway) t += "\nPuerta de enlace: " + gateway;
        t += "\n(Clic para copiar IP)";
        return t;
    }

    signal ipCopied(string ip)

    function copyIp() {
        if (ipAddress && isConnected && ipAddress !== "Detectando..." && ipAddress !== "Sin red") {
            copyProc.copyText(ipAddress);
            service.ipCopied(ipAddress);
            return ipAddress;
        }
        return "";
    }

    Process {
        id: copyProc
        function copyText(str) {
            command = ["wl-copy", str];
            running = true;
            Quickshell.clipboardText = str;
        }
    }

    Process {
        id: ipProc
        command: ["sh", "-c", "ip -j route get 1.1.1.1 2>/dev/null || echo '[]'"]

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                var s = line.trim();
                if (!s || s === "[]") {
                    service.isConnected = false;
                    service.ipAddress = "Sin red";
                    service.interfaceName = "";
                    service.gateway = "";
                    return;
                }
                try {
                    var data = JSON.parse(s);
                    if (Array.isArray(data) && data.length > 0) {
                        var route = data[0];
                        service.ipAddress = route.prefsrc || "Desconocida";
                        service.interfaceName = route.dev || "";
                        service.gateway = route.gateway || "";
                        service.isConnected = true;
                    } else {
                        service.isConnected = false;
                        service.ipAddress = "Sin red";
                    }
                } catch(e) {
                    service.isConnected = false;
                    service.ipAddress = "Sin red";
                }
            }
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!ipProc.running) {
                ipProc.running = true;
            }
        }
    }
}

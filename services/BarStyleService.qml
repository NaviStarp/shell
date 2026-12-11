pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

Item {
    id: service

    // ==========================================
    // BAR STYLE STATE & DEFINITIONS
    // ==========================================
    // Estilos disponibles:
    // 1. "three_pills"  -> Tres islas flotantes independientes (Izquierda, Centro, Derecha)
    // 2. "single_pill"  -> Una sola cápsula / píldora unificada compacta centrada
    // 3. "full_bar"     -> Panel horizontal continuo de borde a borde (estilo clásico)
    // 4. "floating_bar" -> Barra continua flotante con márgenes y bordes redondeados
    property string currentStyle: "three_pills"

    readonly property bool isThreePills:  currentStyle === "three_pills"
    readonly property bool isSinglePill:  currentStyle === "single_pill"
    readonly property bool isFullBar:     currentStyle === "full_bar"
    readonly property bool isFloatingBar: currentStyle === "floating_bar"
    readonly property bool isBarUnified:  currentStyle !== "three_pills"
    readonly property bool isLargeBar:    currentStyle === "full_bar" || currentStyle === "floating_bar"

    readonly property string styleName: {
        switch (currentStyle) {
            case "single_pill":  return "Píldora Única";
            case "full_bar":     return "Barra Completa";
            case "floating_bar": return "Barra Flotante";
            case "three_pills":
            default:             return "3 Píldoras";
        }
    }

    readonly property string styleIcon: {
        switch (currentStyle) {
            case "single_pill":  return "󰔡";
            case "full_bar":     return "󰹹";
            case "floating_bar": return "󰤽";
            case "three_pills":
            default:             return "󱓞";
        }
    }

    signal styleChanged(string newStyle)

    readonly property var stylesList: [
        { "id": "three_pills",  "name": "3 Píldoras",      "icon": "󱓞", "desc": "Islas flotantes segmentadas" },
        { "id": "single_pill",  "name": "Píldora Única",   "icon": "󰔡", "desc": "Cápsula unificada centrada" },
        { "id": "full_bar",     "name": "Barra Completa",  "icon": "󰹹", "desc": "Panel continuo borde a borde" },
        { "id": "floating_bar", "name": "Barra Flotante",  "icon": "󰤽", "desc": "Barra continua con márgenes" }
    ]

    function setStyle(newStyle) {
        var s = (newStyle || "").trim().toLowerCase();
        if (s === "three_pills" || s === "single_pill" || s === "full_bar" || s === "floating_bar") {
            if (service.currentStyle !== s) {
                service.currentStyle = s;
                saveProc.save(s);
                service.styleChanged(s);
            }
        }
    }

    function cycleStyle() {
        var next = "three_pills";
        switch (service.currentStyle) {
            case "three_pills":  next = "single_pill"; break;
            case "single_pill":  next = "full_bar"; break;
            case "full_bar":     next = "floating_bar"; break;
            case "floating_bar": next = "three_pills"; break;
            default:             next = "three_pills"; break;
        }
        service.setStyle(next);
        return service.currentStyle;
    }

    // Persistencia: Guardar y cargar configuración
    Process {
        id: saveProc
        function save(val) {
            command = ["sh", "-c", "echo '" + val + "' > \"$HOME/.config/quickshell/bar_style.txt\""];
            running = true;
        }
    }

    Process {
        id: loadProc
        command: ["sh", "-c", "cat \"$HOME/.config/quickshell/bar_style.txt\" 2>/dev/null || echo 'three_pills'"]
        running: true

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: line => {
                var s = line.trim();
                if (s === "three_pills" || s === "single_pill" || s === "full_bar" || s === "floating_bar") {
                    service.currentStyle = s;
                }
            }
        }
    }
}

pragma Singleton
import QtQuick
import "."

Item {
    id: service

    // ==========================================
    // ANIMATION STYLE STATE & DEFINITIONS
    // ==========================================
    // Estilos de animación disponibles:
    // 1. "fluid"   -> Suave y fluida (Liquid Morph Apple-style, sin rebote, seda pura)
    // 2. "curtain" -> Despliegue en cortina (ancho rápido, altura desplegándose hacia abajo)
    // 3. "snappy"  -> Rápida y precisa (150ms, respuesta instantánea, minimalista)
    // 4. "bounce"  -> Rebote elástico (spring/bounce)
    function validStyle(s) {
        if (s === "fluid" || s === "curtain" || s === "snappy" || s === "bounce") {
            return s;
        }
        return "fluid";
    }

    readonly property string currentStyle: validStyle(ConfigService.animationStyle)

    onCurrentStyleChanged: styleChanged(currentStyle)

    readonly property bool isFluid:   currentStyle === "fluid"
    readonly property bool isCurtain: currentStyle === "curtain"
    readonly property bool isSnappy:  currentStyle === "snappy"
    readonly property bool isBounce:  currentStyle === "bounce"

    readonly property string styleName: {
        switch (currentStyle) {
            case "curtain": return "Cortina";
            case "snappy":  return "Rápida";
            case "bounce":  return "Rebote";
            case "fluid":
            default:        return "Fluida";
        }
    }

    readonly property string styleIcon: {
        switch (currentStyle) {
            case "curtain": return "󱂬";
            case "snappy":  return "󱐋";
            case "bounce":  return "󰁝";
            case "fluid":
            default:        return "󰑮";
        }
    }

    signal styleChanged(string newStyle)

    readonly property var stylesList: [
        { "id": "fluid",   "name": "Fluida (Liquid Morph)",   "icon": "󰑮", "desc": "Suave, moderna y sin rebote (estilo macOS/iOS)" },
        { "id": "curtain", "name": "Cortina (Drop Curtain)", "icon": "󱂬", "desc": "Despliegue vertical deslizante" },
        { "id": "snappy",  "name": "Rápida (Snappy Pop)",    "icon": "󱐋", "desc": "Respuesta instantánea de alta velocidad (150ms)" },
        { "id": "bounce",  "name": "Rebote (Spring Bounce)", "icon": "󰁝", "desc": "Elástica con retroceso y rebote" }
    ]

    // ==========================================
    // DYNAMIC TIMINGS & EASING CURVES
    // ==========================================
    readonly property int expandDuration: {
        switch (currentStyle) {
            case "snappy":  return 150;
            case "curtain": return 280;
            case "bounce":  return 280;
            case "fluid":
            default:        return 260;
        }
    }

    readonly property int collapseDuration: {
        switch (currentStyle) {
            case "snappy":  return 120;
            case "curtain": return 180;
            case "bounce":  return 200;
            case "fluid":
            default:        return 180;
        }
    }

    readonly property int expandWidthDuration: {
        if (currentStyle === "curtain") return 170;
        return expandDuration;
    }

    readonly property int expandHeightDuration: {
        if (currentStyle === "curtain") return 280;
        return expandDuration;
    }

    readonly property int expandEasing: {
        switch (currentStyle) {
            case "bounce":  return Easing.OutBack;
            case "snappy":  return Easing.OutQuad;
            case "curtain": return Easing.OutCubic;
            case "fluid":
            default:        return Easing.OutCubic;
        }
    }

    readonly property int collapseEasing: {
        switch (currentStyle) {
            case "bounce":  return Easing.OutExpo;
            case "snappy":  return Easing.OutQuad;
            case "curtain": return Easing.OutCubic;
            case "fluid":
            default:        return Easing.OutCubic;
        }
    }

    readonly property real overshoot: {
        return currentStyle === "bounce" ? 1.06 : 1.0;
    }

    readonly property int contentFadeInDuration: {
        switch (currentStyle) {
            case "snappy":  return 100;
            case "curtain": return 220;
            case "bounce":  return 190;
            case "fluid":
            default:        return 200;
        }
    }

    readonly property int contentFadeOutDuration: {
        switch (currentStyle) {
            case "snappy":  return 70;
            case "curtain": return 90;
            case "bounce":  return 80;
            case "fluid":
            default:        return 90;
        }
    }

    readonly property int contentOffsetY: {
        switch (currentStyle) {
            case "snappy":  return -4;
            case "curtain": return -14;
            case "bounce":  return -6;
            case "fluid":
            default:        return -8;
        }
    }

    readonly property int idleFadeInDuration: {
        return currentStyle === "snappy" ? 120 : 180;
    }

    readonly property int idleFadeOutDuration: {
        return currentStyle === "snappy" ? 60 : 80;
    }

    readonly property int notifEnterDuration: {
        switch (currentStyle) {
            case "snappy":  return 140;
            case "curtain": return 240;
            case "bounce":  return 260;
            case "fluid":
            default:        return 220;
        }
    }

    readonly property int notifExitDuration: {
        switch (currentStyle) {
            case "snappy":  return 100;
            case "curtain": return 150;
            case "bounce":  return 160;
            case "fluid":
            default:        return 150;
        }
    }

    readonly property int notifSlideDistance: {
        switch (currentStyle) {
            case "snappy":  return 8;
            case "curtain": return 18;
            case "bounce":  return 14;
            case "fluid":
            default:        return 12;
        }
    }

    // ==========================================
    // ACTIONS & PERSISTENCE
    // ==========================================
    function setStyle(newStyle) {
        var s = (newStyle || "").trim().toLowerCase();
        if (s === "fluid" || s === "curtain" || s === "snappy" || s === "bounce") {
            ConfigService.setAnimationStyle(s);
        }
    }

    function cycleStyle() {
        var next = "fluid";
        switch (service.currentStyle) {
            case "fluid":   next = "curtain"; break;
            case "curtain": next = "snappy"; break;
            case "snappy":  next = "bounce"; break;
            case "bounce":  next = "fluid"; break;
            default:        next = "fluid"; break;
        }
        service.setStyle(next);
        return service.currentStyle;
    }
}

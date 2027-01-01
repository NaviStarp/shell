pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    // ==========================================
    // MOTOR DE TEMAS: AURORA POLAR & OBSIDIAN
    // ==========================================
    // Presets disponibles:
    //   - "aurora_dark"  (default: Grafito cómodo #0d1014 + Verde Polar #34d399)
    //   - "aurora_oled"  (Negro puro #000000 + Verde Polar #34d399)
    //   - "aurora_light" (Papel técnico #f6f7f5 + Verde Polar WCAG AA #0f7657)
    //   - "obsidian"     (Tema original Obsidian OLED + Esmeralda #10b981)
    property string themeId: "aurora_dark"

    readonly property string _configPath: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/quickshell-config/config.json"

    function validTheme(id) {
        if (id === "aurora_dark" || id === "aurora_oled" || id === "aurora_light" || id === "obsidian") {
            return id;
        }
        return "aurora_dark";
    }

    function applyTheme(id) {
        var next = validTheme(id);
        if (root.themeId !== next) {
            root.themeId = next;
        }
    }

    // Lectura reactiva en modo solo lectura (solo ConfigService escribe config.json)
    FileView {
        id: themeConfigFile
        path: root._configPath
        blockLoading: true
        watchChanges: true
        printErrors: false

        adapter: JsonAdapter {
            id: themeAdapter
            property string theme: "aurora_dark"
        }

        onLoaded: root.applyTheme(themeAdapter.theme)
        onFileChanged: reload()
    }

    // Modos activos
    readonly property bool isObsidian:        themeId === "obsidian"
    readonly property bool isAurora:          !isObsidian
    readonly property bool isLight:           themeId === "aurora_light"
    readonly property bool isOled:            themeId === "aurora_oled"
    readonly property bool showDotMatrix:     isObsidian
    readonly property bool showAuroraMist:    isAurora
    readonly property bool enableAuroraSweep: isAurora

    // ==========================================
    // ESPECTRO AURORA ÁRTICA (Sweep & feedback)
    // ==========================================
    readonly property color auroraGreen:  isObsidian ? "#10b981" : (isLight ? "#0f7657" : "#34d399")
    readonly property color auroraCyan:   isLight ? "#0e7490" : "#38d9e8"
    readonly property color auroraBlue:   isObsidian ? "#38bdf8" : (isLight ? "#2563eb" : "#60a5fa")
    readonly property color auroraViolet: isLight ? "#6d28d9" : "#a78bfa"

    property int _sweepIndex: 0

    function nextSweepColor() {
        var tones = [root.auroraGreen, root.auroraCyan, root.auroraBlue, root.auroraViolet];
        var chosen = tones[root._sweepIndex % tones.length];
        root._sweepIndex = (root._sweepIndex + 1) % tones.length;
        return chosen;
    }

    readonly property real mistAlpha:  isObsidian ? 0.0 : (isLight ? 0.07 : (isOled ? 0.06 : 0.08))
    readonly property real sweepAlpha: isObsidian ? 0.0 : (isLight ? 0.14 : 0.16)

    // ==========================================
    // FONDOS Y SUPERFICIES
    // ==========================================
    readonly property color background: {
        switch (themeId) {
            case "obsidian":     return "#000000";
            case "aurora_oled":  return "#000000";
            case "aurora_light": return "#f6f7f5";
            case "aurora_dark":
            default:             return "#0d1014";
        }
    }

    readonly property color backgroundPure: {
        switch (themeId) {
            case "obsidian":     return "#000000";
            case "aurora_oled":  return "#000000";
            case "aurora_light": return "#eef0ec";
            case "aurora_dark":
            default:             return "#0a0d11";
        }
    }

    readonly property color surface: {
        switch (themeId) {
            case "obsidian":     return "#050505";
            case "aurora_oled":  return "#06080a";
            case "aurora_light": return "#f6f7f5";
            case "aurora_dark":
            default:             return "#12161c";
        }
    }

    readonly property color surfaceCard: {
        switch (themeId) {
            case "obsidian":     return "#070707";
            case "aurora_oled":  return "#0c0f13";
            case "aurora_light": return "#ffffff";
            case "aurora_dark":
            default:             return "#161b22";
        }
    }

    readonly property color surfacePill: {
        switch (themeId) {
            case "obsidian":     return "#090909";
            case "aurora_oled":  return "#10141a";
            case "aurora_light": return "#eef0ec";
            case "aurora_dark":
            default:             return "#1a202a";
        }
    }

    readonly property color surfaceElevated: {
        switch (themeId) {
            case "obsidian":     return "#111111";
            case "aurora_oled":  return "#141920";
            case "aurora_light": return "#ffffff";
            case "aurora_dark":
            default:             return "#1e2530";
        }
    }

    readonly property color overlay: {
        switch (themeId) {
            case "obsidian":     return "#0a0a0a";
            case "aurora_oled":  return "#06080a";
            case "aurora_light": return "#ffffff";
            case "aurora_dark":
            default:             return "#12161c";
        }
    }

    readonly property color surfaceGlass: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.02, 0.02, 0.02, 0.94);
            case "aurora_oled":  return Qt.rgba(6/255, 8/255, 10/255, 0.96);
            case "aurora_light": return Qt.rgba(246/255, 247/255, 245/255, 0.96);
            case "aurora_dark":
            default:             return Qt.rgba(18/255, 22/255, 28/255, 0.96);
        }
    }

    // ==========================================
    // ACENTO PRINCIPAL (VERDE POLAR / ESMERALDA)
    // ==========================================
    readonly property color primary: {
        switch (themeId) {
            case "obsidian":     return "#10b981";
            case "aurora_light": return "#0f7657";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#34d399";
        }
    }

    readonly property color secondary: {
        switch (themeId) {
            case "aurora_light": return "#0f7657";
            case "obsidian":
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#34d399";
        }
    }

    readonly property color emeraldAccent: {
        switch (themeId) {
            case "obsidian":     return "#059669";
            case "aurora_light": return "#0b5c44";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#10b981";
        }
    }

    readonly property color primaryGlow: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.22);
            case "aurora_oled":  return Qt.rgba(52/255, 211/255, 153/255, 0.10);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.10);
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.12);
        }
    }

    readonly property color primaryGlowHover: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(16/255, 185/255, 129/255, 0.22);
            case "aurora_oled":  return Qt.rgba(52/255, 211/255, 153/255, 0.17);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.17);
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.19);
        }
    }

    readonly property color primarySubtle: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.08);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.05);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.06);
        }
    }

    readonly property color secondaryMuted: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.30);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.26);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.28);
        }
    }

    // ==========================================
    // BORDES Y ELEVACIÓN
    // ==========================================
    readonly property color border: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(1, 1, 1, 0.09);
            case "aurora_oled":  return Qt.rgba(238/255, 242/255, 246/255, 0.10);
            case "aurora_light": return Qt.rgba(18/255, 23/255, 21/255, 0.09);
            case "aurora_dark":
            default:             return Qt.rgba(238/255, 242/255, 246/255, 0.09);
        }
    }

    readonly property color borderHighlight: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(1, 1, 1, 0.14);
            case "aurora_oled":  return Qt.rgba(238/255, 242/255, 246/255, 0.18);
            case "aurora_light": return Qt.rgba(18/255, 23/255, 21/255, 0.16);
            case "aurora_dark":
            default:             return Qt.rgba(238/255, 242/255, 246/255, 0.16);
        }
    }

    readonly property color borderPanel: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.38);
            case "aurora_oled":  return Qt.rgba(238/255, 242/255, 246/255, 0.17);
            case "aurora_light": return Qt.rgba(18/255, 23/255, 21/255, 0.16);
            case "aurora_dark":
            default:             return Qt.rgba(238/255, 242/255, 246/255, 0.15);
        }
    }

    readonly property color borderHover: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.55);
            case "aurora_oled":  return Qt.rgba(52/255, 211/255, 153/255, 0.34);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.42);
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.38);
        }
    }

    readonly property color borderEmerald: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.38);
            case "aurora_oled":  return Qt.rgba(52/255, 211/255, 153/255, 0.25);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.26);
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.28);
        }
    }

    readonly property color borderEmeraldGlow: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.80);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.48);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.48);
        }
    }

    // Estados de interacción
    readonly property color hover: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(1, 1, 1, 0.06);
            case "aurora_light": return Qt.rgba(18/255, 23/255, 21/255, 0.05);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(238/255, 242/255, 246/255, 0.06);
        }
    }

    readonly property color active: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.16);
            case "aurora_light": return Qt.rgba(15/255, 118/255, 87/255, 0.10);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(52/255, 211/255, 153/255, 0.12);
        }
    }

    // ==========================================
    // TIPOGRAFÍA (fuentes instaladas en sistema)
    // ==========================================
    readonly property string fontSans:  "DejaVu Sans"
    readonly property string fontMono:  "JetBrains Mono"
    readonly property string fontEmoji: "Noto Color Emoji"

    readonly property color text: {
        switch (themeId) {
            case "obsidian":     return "#ffffff";
            case "aurora_light": return "#121715";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#eef2f6";
        }
    }

    readonly property color textMuted: {
        switch (themeId) {
            case "obsidian":     return "#9ca3af";
            case "aurora_light": return "#54605b";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#94a0b0";
        }
    }

    readonly property color textDim: {
        switch (themeId) {
            case "obsidian":     return "#64748b";
            case "aurora_light": return "#64706b";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#647082";
        }
    }

    readonly property color textTechnical: {
        switch (themeId) {
            case "obsidian":     return "#10b981";
            case "aurora_light": return "#0f7657";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#34d399";
        }
    }

    readonly property color onPrimary: {
        switch (themeId) {
            case "obsidian":     return "#010302";
            case "aurora_light": return "#f6f7f5";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#0d1014";
        }
    }

    readonly property color textOtherMonth: {
        switch (themeId) {
            case "obsidian":     return "#2d3732";
            case "aurora_oled":  return "#353e4a";
            case "aurora_light": return "#b0b8b4";
            case "aurora_dark":
            default:             return "#3c4654";
        }
    }

    // ==========================================
    // SEÑALIZACIÓN SEMÁNTICA (uso estricto)
    // ==========================================
    readonly property color error: {
        switch (themeId) {
            case "obsidian":     return "#ef4444";
            case "aurora_light": return "#dc2626";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#f87171";
        }
    }

    readonly property color danger: error

    readonly property color dangerSurface: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.937, 0.267, 0.267, 0.16);
            case "aurora_light": return Qt.rgba(220/255, 38/255, 38/255, 0.10);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(248/255, 113/255, 113/255, 0.14);
        }
    }

    readonly property color dangerSurfaceHover: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(239/255, 68/255, 68/255, 0.22);
            case "aurora_light": return Qt.rgba(220/255, 38/255, 38/255, 0.17);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(248/255, 113/255, 113/255, 0.22);
        }
    }

    readonly property color warning: {
        switch (themeId) {
            case "obsidian":     return "#f59e0b";
            case "aurora_light": return "#b45309";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#fbbf24";
        }
    }

    readonly property color warningSurface: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(245/255, 158/255, 11/255, 0.12);
            case "aurora_light": return Qt.rgba(180/255, 83/255, 9/255, 0.10);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(251/255, 191/255, 36/255, 0.12);
        }
    }

    readonly property color success: primary

    readonly property color info: {
        switch (themeId) {
            case "obsidian":     return "#38bdf8";
            case "aurora_light": return "#2563eb";
            case "aurora_oled":
            case "aurora_dark":
            default:             return "#60a5fa";
        }
    }

    // ==========================================
    // DECORACIONES CAD & SUPERFICIES AUXILIARES
    // ==========================================
    readonly property color cadMark: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(0.063, 0.725, 0.506, 0.45);
            case "aurora_light": return Qt.rgba(18/255, 23/255, 21/255, 0.22);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(238/255, 242/255, 246/255, 0.20);
        }
    }

    readonly property color cadMarkMuted: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(1, 1, 1, 0.15);
            case "aurora_light": return Qt.rgba(18/255, 23/255, 21/255, 0.12);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(238/255, 242/255, 246/255, 0.12);
        }
    }

    readonly property color specularLine: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(1, 1, 1, 0.06);
            case "aurora_light": return Qt.rgba(18/255, 23/255, 21/255, 0.04);
            case "aurora_oled":
            case "aurora_dark":
            default:             return Qt.rgba(238/255, 242/255, 246/255, 0.06);
        }
    }

    readonly property color mediaBg: {
        switch (themeId) {
            case "obsidian":     return "#000000";
            case "aurora_oled":  return "#000000";
            case "aurora_light": return "#eef0ec";
            case "aurora_dark":
            default:             return "#0a0d11";
        }
    }

    readonly property color scrim: {
        switch (themeId) {
            case "obsidian":     return Qt.rgba(1/255, 3/255, 2/255, 0.85);
            case "aurora_oled":  return Qt.rgba(0, 0, 0, 0.86);
            case "aurora_light": return Qt.rgba(246/255, 247/255, 245/255, 0.88);
            case "aurora_dark":
            default:             return Qt.rgba(13/255, 16/255, 20/255, 0.84);
        }
    }

    // ==========================================
    // RADIOS EQUILIBRADOS
    // ==========================================
    readonly property int radiusXs: isObsidian ? 3 : 4
    readonly property int radiusSm: isObsidian ? 5 : 6
    readonly property int radiusMd: isObsidian ? 6 : 8
    readonly property int radiusLg: isObsidian ? 8 : 10
    readonly property int radiusXl: 10
}

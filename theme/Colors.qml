pragma Singleton
import QtQuick

QtObject {
    // ==========================================
    // PALETA OBSIDIAN BLACK - TRUE OLED & EMERALD
    // ==========================================

    // Fondos principales en escala negro azabache absoluto (OLED True Black)
    readonly property color background:        "#000000"
    readonly property color backgroundPure:    "#000000"

    // Superficies negro puro profundo con contraste limpio y neutro
    readonly property color surface:           "#050505" // Superficie base negro obsidiana puro
    readonly property color surfacePill:       "#090909" // Pistas y píldoras en reposo
    readonly property color surfaceElevated:   "#111111" // Superficies elevadas y hover cards
    readonly property color surfaceCard:       "#070707" // Tarjetas y paneles modales
    readonly property color overlay:           "#0a0a0a" // Capas de fondo flotantes
    readonly property color surfaceGlass:      Qt.rgba(0.02, 0.02, 0.02, 0.94) // Cristal negro OLED

    // Acento Esmeralda (#10b981) - OLED Vivid Laser
    readonly property color primary:           "#10b981" // Esmeralda vibrante
    readonly property color primaryGlow:       Qt.rgba(0.063, 0.725, 0.506, 0.22)
    readonly property color primarySubtle:     Qt.rgba(0.063, 0.725, 0.506, 0.08)
    readonly property color secondary:         "#34d399" // Esmeralda claro / highlight
    readonly property color secondaryMuted:    Qt.rgba(0.063, 0.725, 0.506, 0.30)
    readonly property color emeraldAccent:     "#059669" // Esmeralda profundo de apoyo

    // Bordes de alta definición con acentos esmeralda y blanco translúcido
    readonly property color border:            Qt.rgba(1, 1, 1, 0.09)
    readonly property color borderHover:       Qt.rgba(0.063, 0.725, 0.506, 0.55) // Borde hover con acento verde
    readonly property color borderHighlight:   Qt.rgba(1, 1, 1, 0.14)
    readonly property color borderEmerald:     Qt.rgba(0.063, 0.725, 0.506, 0.38)
    readonly property color borderEmeraldGlow: Qt.rgba(0.063, 0.725, 0.506, 0.80)

    // Estados de interacción
    readonly property color hover:             Qt.rgba(1, 1, 1, 0.06)
    readonly property color active:            Qt.rgba(0.063, 0.725, 0.506, 0.16)

    // Tipografía nítida de alto contraste sobre fondo negro
    readonly property string fontSans:         "DejaVu Sans"
    readonly property string fontMono:         "JetBrains Mono"
    readonly property string fontEmoji:        "Noto Color Emoji"

    readonly property color text:              "#ffffff" // Blanco puro brillante
    readonly property color textMuted:         "#9ca3af" // Gris medio nítido
    readonly property color textDim:           "#64748b" // Metadatos tenues
    readonly property color textTechnical:     "#10b981" // Verde esmeralda técnico

    // Estados del sistema
    readonly property color error:             "#ef4444"
    readonly property color danger:            "#ef4444"
    readonly property color dangerSurface:     Qt.rgba(0.937, 0.267, 0.267, 0.16)
    readonly property color warning:           "#f59e0b"
    readonly property color info:              "#38bdf8"

    // Decoraciones CAD sutiles con tono esmeralda
    readonly property color cadMark:           Qt.rgba(0.063, 0.725, 0.506, 0.45)
    readonly property color cadMarkMuted:      Qt.rgba(1, 1, 1, 0.15)

    // Radios refinados (acordes con SwayFX corner_radius 10)
    readonly property int radiusXs:            3
    readonly property int radiusSm:            5
    readonly property int radiusMd:            6
    readonly property int radiusLg:            8
    readonly property int radiusXl:            10
}

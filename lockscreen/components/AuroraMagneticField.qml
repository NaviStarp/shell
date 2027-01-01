import QtQuick
import "../theme"

Item {
    id: root
    anchors.fill: parent
    clip: true
    enabled: false
    visible: Colors.isAurora

    // ==========================================
    // CAMPOS MAGNÉTICOS DE AURORA BOREAL (GPU)
    // Renderizado nativo con Qt6 ShaderEffect
    // (sin Canvas FBO ni artefactos rectangulares)
    // ==========================================
    property bool active: true
    property bool showAuth: false
    property real safeRadiusScale: showAuth ? 1.24 : 1.0

    Behavior on safeRadiusScale {
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutCubic
        }
    }

    ShaderEffect {
        id: shader
        anchors.fill: parent

        property real uTime: 0.0
        property real uWidth: width
        property real uHeight: height
        property real uSafeScale: root.safeRadiusScale
        property real uIsLight: Colors.isLight ? 1.0 : 0.0
        property color uBgColor: Colors.background
        property color uGreen: Colors.auroraGreen
        property color uCyan: Colors.auroraCyan
        property color uBlue: Colors.auroraBlue
        property color uViolet: Colors.auroraViolet

        NumberAnimation on uTime {
            from: 0.0
            to: 6283.1853
            duration: 6283185
            loops: Animation.Infinite
            running: root.active && root.visible
        }

        fragmentShader: Qt.resolvedUrl("aurora_magnetic.frag.qsb")
    }
}

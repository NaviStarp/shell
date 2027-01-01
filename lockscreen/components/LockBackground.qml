import QtQuick
import "../theme"
import "../shared"

Item {
    id: root

    property bool entered: false
    property bool showAuth: false

    anchors.fill: parent

    Rectangle {
        anchors.fill: parent
        color: Colors.background
    }

    // Brillo ambiental esmeralda central difuso (solo tema Obsidian)
    Item {
        anchors.centerIn: parent
        width: Math.min(parent.width, 1000)
        height: Math.min(parent.height, 800)
        visible: !Colors.isAurora
        opacity: root.entered ? 1.0 : 0.0

        Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: parent.height
            radius: Math.min(width, height) / 2
            color: Colors.primary
            opacity: 0.05
        }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.6
            height: parent.height * 0.6
            radius: Math.min(width, height) / 2
            color: Colors.primary
            opacity: 0.08
        }
    }

    // Micro dot-matrix CAD (solo tema Obsidian)
    DotMatrixBackground {
        spacing: 24
        dotOpacity: root.entered ? 0.03 : 0.0
        Behavior on dotOpacity { NumberAnimation { duration: 500 } }
    }

    // Campos magnéticos animados de aurora boreal (GPU ShaderEffect, solo Aurora Polar)
    // Incluye la bruma polar superior sin usar Canvas FBO
    AuroraMagneticField {
        active: root.entered
        showAuth: root.showAuth
        opacity: root.entered ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }
    }

    // Marcas CAD perimetrales en las esquinas de la pantalla
    CadCornerMarks {
        markSize: 10
        markColor: Colors.isAurora ? Colors.cadMark : Colors.primary
        opacity: root.entered ? (Colors.isAurora ? 0.85 : 0.4) : 0.0
        Behavior on opacity { NumberAnimation { duration: 400 } }
    }
}

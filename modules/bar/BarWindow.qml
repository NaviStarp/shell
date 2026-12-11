import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"

PanelWindow {
    id: barWindowInstance

    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }

    readonly property string currentStyle: BarStyleService.currentStyle
    readonly property bool isBarUnified: BarStyleService.isBarUnified

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: {
        switch (barWindowInstance.currentStyle) {
            case "full_bar":     return 38;
            case "floating_bar": return 44;
            case "single_pill":  return 44;
            case "three_pills":
            default:             return 46;
        }
    }
    WlrLayershell.keyboardFocus: activeModule !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    implicitHeight: 520
    color: "transparent"

    property string activeModule: ""

    function toggleModule(name) {
        activeModule = (activeModule === name) ? "" : name;
    }

    function closeModule() {
        activeModule = "";
    }

    Shortcut {
        sequence: "Escape"
        enabled: barWindowInstance.activeModule !== ""
        onActivated: barWindowInstance.activeModule = ""
    }

    // Input mask: solo los elementos visibles capturan clics; el resto es transparente a Wayland
    mask: Region {
        item: barWindowInstance.isBarUnified ? barContainer : leftPill

        Region {
            item: barWindowInstance.isBarUnified ? null : centerPill
        }

        Region {
            item: barWindowInstance.isBarUnified ? null : rightPill
        }

        Region {
            item: (barWindowInstance.isBarUnified && centerPill.isExpanded) ? centerPill : null
        }

        Region {
            item: barWindowInstance.activeModule !== "" ? dismissBackdrop : null
        }
    }

    // Fondo transparente para descartar la isla dinámica al hacer clic fuera
    MouseArea {
        id: dismissBackdrop
        anchors.fill: parent
        visible: barWindowInstance.activeModule !== ""
        z: 1
        onClicked: barWindowInstance.activeModule = ""
    }

    readonly property real singlePillW: Math.max(leftPill.width + centerPill.idleW + rightPill.width + 16, 620)

    // ==========================================
    // CONTENEDOR DE BARRA UNIFICADA / PÍLDORA ÚNICA
    // ==========================================
    Rectangle {
        id: barContainer
        z: 1
        visible: opacity > 0.01
        opacity: barWindowInstance.isBarUnified ? 1.0 : 0.0

        x: {
            switch (barWindowInstance.currentStyle) {
                case "full_bar":     return 0;
                case "floating_bar": return 12;
                case "single_pill":  return Math.round((barWindowInstance.width - width) / 2);
                default:             return 0;
            }
        }
        y: {
            switch (barWindowInstance.currentStyle) {
                case "full_bar":     return 0;
                case "floating_bar": return 8;
                case "single_pill":  return 8;
                default:             return 8;
            }
        }
        width: {
            switch (barWindowInstance.currentStyle) {
                case "full_bar":     return barWindowInstance.width;
                case "floating_bar": return Math.max(0, barWindowInstance.width - 24);
                case "single_pill":  return barWindowInstance.singlePillW;
                default:             return 0;
            }
        }
        height: {
            switch (barWindowInstance.currentStyle) {
                case "full_bar":     return 38;
                case "floating_bar": return 36;
                case "single_pill":  return 34;
                default:             return 32;
            }
        }
        radius: {
            switch (barWindowInstance.currentStyle) {
                case "full_bar":     return 0;
                case "floating_bar": return 18;
                case "single_pill":  return 17;
                default:             return 16;
            }
        }

        color: Colors.surface
        border.color: barWindowInstance.currentStyle === "full_bar" ? "transparent" : Colors.borderEmerald
        border.width: barWindowInstance.currentStyle === "full_bar" ? 0 : 1

        Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }

        // Borde inferior para estilo Barra Completa (Full Bar)
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: Colors.border
            visible: barWindowInstance.currentStyle === "full_bar"
        }
    }

    // ==========================================
    // PÍLDORAS / CONTROLES
    // ==========================================
    LeftPill {
        id: leftPill
        barWindow: barWindowInstance
        targetX: {
            switch (barWindowInstance.currentStyle) {
                case "single_pill":  return barContainer.x + 6;
                case "full_bar":     return 14;
                case "floating_bar": return 20;
                case "three_pills":
                default:             return 12;
            }
        }
        targetY: {
            switch (barWindowInstance.currentStyle) {
                case "single_pill":  return barContainer.y + 1;
                case "full_bar":     return 3;
                case "floating_bar": return 10;
                case "three_pills":
                default:             return 8;
            }
        }
    }

    RightPill {
        id: rightPill
        barWindow: barWindowInstance
        targetX: {
            switch (barWindowInstance.currentStyle) {
                case "single_pill":  return barContainer.x + barContainer.width - rightPill.width - 6;
                case "full_bar":     return barWindowInstance.width - rightPill.width - 14;
                case "floating_bar": return barWindowInstance.width - rightPill.width - 20;
                case "three_pills":
                default:             return barWindowInstance.width - rightPill.width - 12;
            }
        }
        targetY: {
            switch (barWindowInstance.currentStyle) {
                case "single_pill":  return barContainer.y + 1;
                case "full_bar":     return 3;
                case "floating_bar": return 10;
                case "three_pills":
                default:             return 8;
            }
        }
    }

    CenterPill {
        id: centerPill
        barWindow: barWindowInstance
        targetX: Math.round((barWindowInstance.width - centerPill.width) / 2)
        targetY: {
            if (centerPill.isExpanded) {
                switch (barWindowInstance.currentStyle) {
                    case "single_pill":  return 48;
                    case "full_bar":     return 44;
                    case "floating_bar": return 50;
                    case "three_pills":
                    default:             return 8;
                }
            } else {
                switch (barWindowInstance.currentStyle) {
                    case "single_pill":  return barContainer.y + 1;
                    case "full_bar":     return 3;
                    case "floating_bar": return 10;
                    case "three_pills":
                    default:             return 8;
                }
            }
        }
    }

    Connections {
        target: NotificationService
        function onNotificationActivated() {
            if (barWindowInstance.activeModule === "notifications") {
                barWindowInstance.activeModule = "";
            }
        }
    }
}

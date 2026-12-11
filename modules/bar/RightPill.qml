import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../components"
import "../../services"
import "widgets"

Rectangle {
    id: rightPill

    property var barWindow: null

    readonly property string activeModule: barWindow ? barWindow.activeModule : ""

    property real targetX: parent ? (parent.width - width - 12) : 0
    property real targetY: 8

    x: targetX
    y: targetY

    Behavior on x {
        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }
    Behavior on y {
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    height: 32
    width: rightRow.implicitWidth + 14
    radius: height / 2
    color: BarStyleService.isBarUnified ? "transparent" : Colors.surface
    border.color: BarStyleService.isBarUnified
        ? "transparent"
        : ((activeModule !== "" && activeModule !== "launcher" && activeModule !== "calendar")
            ? Colors.borderEmeraldGlow : Colors.border)
    border.width: BarStyleService.isBarUnified ? 0 : 1
    clip: true
    z: 2

    Behavior on color { ColorAnimation { duration: 180 } }
    Behavior on border.color { ColorAnimation { duration: 180 } }

    RowLayout {
        id: rightRow
        anchors.centerIn: parent
        spacing: 5

        // ==========================================
        // INFORMACIÓN EXTENDIDA (Barras Grandes: Completa / Flotante)
        // ==========================================
        // Clúster Integrado de Telemetría (Cápsula de Estado Inteligente)
        StatusCluster {
            barWindow: rightPill.barWindow
            visible: BarStyleService.isLargeBar
            Layout.alignment: Qt.AlignVCenter
        }

        // Bandeja del sistema (System Tray) con soporte DBusMenu y activación
        SystemTrayWidget {
            id: sysTray
            barWindow: rightPill.barWindow
            visible: BarStyleService.isLargeBar || sysTray.count > 0
            Layout.alignment: Qt.AlignVCenter
        }

        // Separador para separar widgets de botones de acción
        Rectangle {
            width: 1
            height: 12
            color: Colors.border
            Layout.alignment: Qt.AlignVCenter
            visible: BarStyleService.isLargeBar || sysTray.visible
        }

        // Wallpaper Picker
        BarIconButton {
            icon: "󰸉"
            width: 26
            height: 24
            radius: height / 2
            Layout.alignment: Qt.AlignVCenter
            isActive: rightPill.activeModule === "wallpaper"
            activeColor: Colors.primary
            onClicked: if (barWindow) barWindow.toggleModule("wallpaper")
        }

        // Clipboard Manager
        BarIconButton {
            icon: "󰅍"
            width: 26
            height: 24
            radius: height / 2
            Layout.alignment: Qt.AlignVCenter
            isActive: rightPill.activeModule === "clipboard"
            activeColor: Colors.primary
            onClicked: if (barWindow) barWindow.toggleModule("clipboard")
        }

        // Divider
        Rectangle {
            width: 1
            height: 12
            color: Colors.border
            Layout.alignment: Qt.AlignVCenter
        }

        // Notification Center
        BarIconButton {
            icon: NotificationService.dndEnabled ? "󰂛" : (NotificationService.notificationList.length > 0 ? "󱅫" : "󰂚")
            width: 26
            height: 24
            radius: height / 2
            Layout.alignment: Qt.AlignVCenter
            isActive: rightPill.activeModule === "notifications"
            activeColor: Colors.primary
            onClicked: if (barWindow) barWindow.toggleModule("notifications")

            // Active notifications micro LED
            Rectangle {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 3
                width: 5
                height: 5
                radius: 2.5
                color: NotificationService.dndEnabled ? Colors.danger : Colors.primary
                visible: NotificationService.notificationList.length > 0
            }
        }

        // Selector de estilo de barra (Click Izquierdo: Estilo de Barra | Click Derecho: Estilo de Animación)
        BarIconButton {
            icon: BarStyleService.styleIcon
            width: 26
            height: 24
            radius: height / 2
            Layout.alignment: Qt.AlignVCenter
            iconColor: Colors.text
            activeColor: Colors.primary
            onClicked: BarStyleService.cycleStyle()
            onRightClicked: AnimationService.cycleStyle()
        }

        // Power Menu
        BarIconButton {
            icon: "󰐥"
            width: 26
            height: 24
            radius: height / 2
            Layout.alignment: Qt.AlignVCenter
            danger: true
            isActive: rightPill.activeModule === "power"
            onClicked: if (barWindow) barWindow.toggleModule("power")
        }
    }
}

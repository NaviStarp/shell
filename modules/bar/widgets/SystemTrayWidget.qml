import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import "../../../theme"
import "../../../services"

Row {
    id: root

    property var barWindow: null
    readonly property alias count: trayRepeater.count
    visible: count > 0
    spacing: 4

    function getIconSource(item) {
        if (!item) return "";
        var idStr = ((item.id || "") + " " + (item.tooltipTitle || "") + " " + (item.title || "")).toLowerCase();

        // Resolución explícita para Vesktop / Discord (evita el pixmap monocromático oscuro de Chromium)
        if (idStr.includes("vesktop") || idStr.includes("discord")) {
            var vIcon = Quickshell.iconPath("vesktop");
            if (vIcon && vIcon.trim() !== "") return vIcon;
            var dIcon = Quickshell.iconPath("discord");
            if (dIcon && dIcon.trim() !== "") return dIcon;
            return "vesktop";
        }

        // Resolución para KDE Connect
        if (idStr.includes("kdeconnect")) {
            var kIcon = Quickshell.iconPath("kdeconnect");
            if (kIcon && kIcon.trim() !== "") return kIcon;
            return "kdeconnect";
        }

        // Si la aplicación provee un nombre de icono válido
        if (item.icon && item.icon.trim() !== "") {
            return item.icon;
        }

        // Otras aplicaciones comunes
        if (idStr.includes("steam")) return Quickshell.iconPath("steam") || "steam";
        if (idStr.includes("spotify")) return Quickshell.iconPath("spotify") || "spotify";
        if (idStr.includes("obs")) return Quickshell.iconPath("obs") || "obs";
        if (idStr.includes("telegram")) return Quickshell.iconPath("telegram") || "telegram";

        return "";
    }

    Repeater {
        id: trayRepeater
        model: SystemTray.items

        Rectangle {
            id: itemRoot
            required property var modelData

            width: 26
            height: 24
            radius: height / 2

            color: itemMouse.containsMouse ? Colors.surfaceElevated : "transparent"
            border.color: itemMouse.containsMouse ? Colors.borderEmerald : "transparent"
            border.width: 1

            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on border.color { ColorAnimation { duration: 120 } }

            scale: itemMouse.pressed ? 0.90 : 1.0
            Behavior on scale { NumberAnimation { duration: 70; easing.type: Easing.OutQuad } }

            // Menú contextual nativo DBusMenu posicionado automáticamente relativo al icono
            QsMenuAnchor {
                id: menuAnchor
                menu: itemRoot.modelData ? itemRoot.modelData.menu : null
                anchor.item: itemRoot
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }

            IconImage {
                id: trayIcon
                anchors.centerIn: parent
                width: 16
                height: 16
                source: root.getIconSource(itemRoot.modelData)
            }

            // Fallback si no hay icono disponible o falla la carga
            Text {
                anchors.centerIn: parent
                visible: trayIcon.status !== Image.Ready
                text: {
                    if (!itemRoot.modelData) return "󰍜";
                    var t = (itemRoot.modelData.title || itemRoot.modelData.id || "").trim();
                    return t.length > 0 ? t.charAt(0).toUpperCase() : "󰍜";
                }
                color: Colors.text
                font.family: Colors.fontSans
                font.pixelSize: 10
                font.bold: true
            }

            MouseArea {
                id: itemMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                onClicked: mouse => {
                    if (!itemRoot.modelData) return;

                    var idLower = ((itemRoot.modelData.id || "") + " " + (itemRoot.modelData.title || "")).toLowerCase();

                    if (mouse.button === Qt.RightButton) {
                        // Clic derecho: desplegar el menú nativo de la aplicación si dispone de él
                        if (itemRoot.modelData.hasMenu && menuAnchor.menu) {
                            if (menuAnchor.visible) {
                                menuAnchor.close();
                            } else {
                                menuAnchor.open();
                            }
                        } else {
                            itemRoot.modelData.secondaryActivate();
                        }
                    } else if (mouse.button === Qt.LeftButton) {
                        // Clic izquierdo: si la app solo funciona por menú, abrirlo; de lo contrario activar ventana
                        if (itemRoot.modelData.onlyMenu && itemRoot.modelData.hasMenu && menuAnchor.menu) {
                            if (menuAnchor.visible) {
                                menuAnchor.close();
                            } else {
                                menuAnchor.open();
                            }
                        } else {
                            // Enviar señal de activación estándar
                            itemRoot.modelData.activate();

                            // En Sway, forzar foco de ventana si es una aplicación conocida
                            if (idLower.includes("vesktop")) {
                                SwayService.exec("swaymsg '[app_id=vesktop] focus'");
                            } else if (idLower.includes("discord")) {
                                SwayService.exec("swaymsg '[app_id=discord] focus'");
                            }
                        }
                    } else if (mouse.button === Qt.MiddleButton) {
                        itemRoot.modelData.secondaryActivate();
                    }
                }
            }
        }
    }
}

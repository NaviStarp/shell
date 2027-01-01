import QtQuick
import QtQuick.Effects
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

        Item {
            id: itemRoot
            required property var modelData

            readonly property bool isActive: menuAnchor.visible
            readonly property bool isHovered: itemMouse.containsMouse
            readonly property bool isHighlighted: itemRoot.isActive || itemRoot.isHovered

            width: 26
            height: 24

            // Menú contextual nativo DBusMenu posicionado automáticamente relativo al icono
            QsMenuAnchor {
                id: menuAnchor
                menu: itemRoot.modelData ? itemRoot.modelData.menu : null
                anchor.item: itemRoot
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }

            // Icono con iluminación suave en hover o menú activo
            Item {
                id: trayIconContainer
                anchors.fill: parent

                layer.enabled: itemRoot.isHighlighted
                layer.smooth: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Colors.primary
                    shadowBlur: Colors.isLight ? 0.30 : 0.60
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                    shadowOpacity: itemRoot.isActive
                        ? (Colors.isLight ? 0.35 : 0.85)
                        : (Colors.isLight ? 0.25 : 0.65)
                    shadowScale: 1.0
                }

                IconImage {
                    id: trayIcon
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1.5
                    width: 16
                    height: 16
                    source: root.getIconSource(itemRoot.modelData)
                    scale: itemMouse.pressed ? 0.90 : (itemRoot.isActive ? 1.08 : (itemRoot.isHovered ? 1.05 : 1.0))

                    Behavior on scale {
                        NumberAnimation {
                            duration: itemMouse.pressed ? 70 : 180
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.15
                        }
                    }
                }

                // Fallback si no hay icono disponible o falla la carga
                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1.5
                    visible: trayIcon.status !== Image.Ready
                    text: {
                        if (!itemRoot.modelData) return "󰍜";
                        var t = (itemRoot.modelData.title || itemRoot.modelData.id || "").trim();
                        return t.length > 0 ? t.charAt(0).toUpperCase() : "󰍜";
                    }
                    color: itemRoot.isHighlighted ? Colors.primary : Colors.text
                    font.family: Colors.fontSans
                    font.pixelSize: 10
                    font.bold: true
                    scale: itemMouse.pressed ? 0.90 : (itemRoot.isActive ? 1.08 : (itemRoot.isHovered ? 1.05 : 1.0))

                    Behavior on color { ColorAnimation { duration: 140 } }
                    Behavior on scale {
                        NumberAnimation {
                            duration: itemMouse.pressed ? 70 : 180
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.15
                        }
                    }
                }
            }

            // Barra horizontal inferior iluminada (mismo estilo que los workspaces)
            Item {
                id: trayBarContainer
                z: 3
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -3
                width: 28
                height: 10

                visible: opacity > 0.01
                opacity: itemRoot.isActive ? 1.0 : (itemRoot.isHovered ? 0.75 : 0.0)
                scale: itemMouse.pressed ? 0.88 : 1.0

                layer.enabled: !Colors.isLight && trayBarContainer.visible
                layer.smooth: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Colors.primary
                    shadowBlur: 0.6
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                    shadowOpacity: itemRoot.isActive ? 0.75 : 0.55
                }

                Behavior on opacity { NumberAnimation { duration: 150 } }
                Behavior on scale {
                    NumberAnimation {
                        duration: 80
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.15
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: itemRoot.isActive ? 16 : (itemRoot.isHovered ? 12 : 4)
                    height: 2
                    radius: 1
                    color: Colors.primary

                    Behavior on width {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutCubic
                        }
                    }
                }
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

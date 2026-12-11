import QtQuick
import QtQuick.Layouts
import "../../../theme"
import "../../../services"

Rectangle {
    id: root

    property var barWindow: null

    readonly property bool isControlActive: barWindow && barWindow.activeModule === "control"
    property bool ipCopiedFeedback: false

    Timer {
        id: copyTimer
        interval: 1800
        repeat: false
        onTriggered: root.ipCopiedFeedback = false
    }

    Connections {
        target: NetworkService
        function onIpCopied() {
            root.ipCopiedFeedback = true;
            copyTimer.restart();
        }
    }

    height: 24
    width: contentRow.implicitWidth + 18
    radius: height / 2

    // Estilo minimalista, limpio y moderno sin cajas circulares ni puntos parpadeantes
    color: root.ipCopiedFeedback
        ? Qt.rgba(16/255, 185/255, 129/255, 0.16)
        : (root.isControlActive
            ? Qt.rgba(16/255, 185/255, 129/255, 0.12)
            : (mouseArea.containsMouse ? Colors.surfaceElevated : Colors.surface))

    border.color: root.ipCopiedFeedback
        ? Colors.primary
        : (root.isControlActive
            ? Colors.borderEmeraldGlow
            : (mouseArea.containsMouse ? Colors.borderEmerald : Colors.border))
    border.width: 1

    scale: mouseArea.pressed ? 0.95 : 1.0

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 70; easing.type: Easing.OutQuad } }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 6

        // Icono nítido sin círculo artificial alrededor
        Text {
            text: root.ipCopiedFeedback ? "󰄬" : NetworkService.icon
            color: root.ipCopiedFeedback
                ? Colors.primary
                : (NetworkService.isConnected ? Colors.primary : Colors.danger)
            font.family: Colors.fontMono
            font.pixelSize: 11
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color { ColorAnimation { duration: 120 } }
        }

        // Dirección IP en tipografía monospace refinada
        Text {
            text: root.ipCopiedFeedback ? "¡Copiada!" : NetworkService.ipAddress
            color: root.ipCopiedFeedback
                ? Colors.primary
                : (mouseArea.containsMouse ? Colors.text : Colors.textMuted)
            font.family: Colors.fontMono
            font.pixelSize: 10
            font.weight: root.ipCopiedFeedback ? Font.Bold : Font.Medium
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) {
                // Clic izquierdo: Copiar la dirección IP al portapapeles
                NetworkService.copyIp();
            } else if (mouse.button === Qt.RightButton || mouse.button === Qt.MiddleButton) {
                // Clic derecho o central: Desplegar el Centro de Control
                if (root.barWindow) {
                    root.barWindow.toggleModule("control");
                }
            }
        }

        onDoubleClicked: {
            // Doble clic también despliega el Centro de Control
            if (root.barWindow) {
                root.barWindow.toggleModule("control");
            }
        }
    }
}

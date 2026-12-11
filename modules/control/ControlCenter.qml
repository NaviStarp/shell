import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../theme"
import "../../components"
import "../../services"

Item {
    id: root

    signal closeRequested()

    property bool ipCopiedFeedback: false

    Timer {
        id: copiedTimer
        interval: 2000
        repeat: false
        onTriggered: root.ipCopiedFeedback = false
    }

    Connections {
        target: NetworkService
        function onIpCopied() {
            root.ipCopiedFeedback = true;
            copiedTimer.restart();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // ==========================================
        // 1. CABECERA ELEGANTE
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                width: 28
                height: 28
                radius: 14
                color: Qt.rgba(16/255, 185/255, 129/255, 0.15)
                border.color: Colors.borderEmerald
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "󰍛"
                    color: Colors.primary
                    font.family: Colors.fontMono
                    font.pixelSize: 14
                }
            }

            ColumnLayout {
                spacing: 1

                Text {
                    text: "CENTRO DE CONTROL & TELEMETRÍA"
                    color: Colors.text
                    font.family: Colors.fontSans
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 0.5
                }

                Text {
                    text: "Estado del sistema, conectividad y control en tiempo real"
                    color: Colors.textDim
                    font.family: Colors.fontSans
                    font.pixelSize: 10
                }
            }

            Item {
                Layout.fillWidth: true
            }

            // Botón de cerrar alineado totalmente a la derecha
            Rectangle {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                width: 26
                height: 26
                radius: 13
                color: closeMouse.containsMouse ? Colors.surfaceElevated : "transparent"
                border.color: closeMouse.containsMouse ? Colors.borderHover : "transparent"
                border.width: 1

                scale: closeMouse.pressed ? 0.90 : (closeMouse.containsMouse ? 1.08 : 1.0)
                Behavior on scale { NumberAnimation { duration: 80; easing.type: Easing.OutQuad } }
                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on border.color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: "󰅖"
                    color: closeMouse.containsMouse ? Colors.danger : Colors.textMuted
                    font.family: Colors.fontMono
                    font.pixelSize: 12
                    font.bold: true
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        // ==========================================
        // 2. FILA PRINCIPAL: AUDIO Y RED
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 120
            spacing: 10

            // ------------------------------------------
            // TARJETA DE AUDIO
            // ------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 12
                color: Colors.surfaceElevated
                border.color: Colors.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true

                        Row {
                            spacing: 6
                            Layout.alignment: Qt.AlignVCenter

                            Text {
                                text: AudioService.icon
                                color: AudioService.isMuted ? Colors.danger : Colors.primary
                                font.family: Colors.fontMono
                                font.pixelSize: 14
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: "Volumen"
                                color: Colors.text
                                font.family: Colors.fontSans
                                font.pixelSize: 11
                                font.bold: true
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: AudioService.isMuted ? "SILENCIADO" : (AudioService.volume + "%")
                            color: AudioService.isMuted ? Colors.danger : Colors.primary
                            font.family: Colors.fontMono
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }

                    // Slider interactivo moderno
                    Item {
                        id: sliderTrack
                        Layout.fillWidth: true
                        Layout.preferredHeight: 22

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: 6
                            radius: 3
                            color: Colors.surface
                            border.color: Colors.border
                            border.width: 1

                            // Relleno de volumen
                            Rectangle {
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                width: Math.max(0, Math.min(parent.width, parent.width * (AudioService.isMuted ? 0 : (AudioService.volume / 100.0))))
                                radius: 3
                                color: AudioService.isMuted ? Colors.danger : Colors.primary

                                Behavior on width {
                                    enabled: !sliderMouse.drag.active
                                    NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
                                }
                            }
                        }

                        // Manija (Thumb) interactiva
                        Rectangle {
                            id: thumb
                            x: Math.max(0, Math.min(sliderTrack.width - width, (sliderTrack.width - width) * (AudioService.isMuted ? 0 : (AudioService.volume / 100.0))))
                            anchors.verticalCenter: parent.verticalCenter
                            width: 14
                            height: 14
                            radius: 7
                            color: Colors.surface
                            border.color: AudioService.isMuted ? Colors.danger : Colors.primary
                            border.width: 2

                            Behavior on x {
                                enabled: !sliderMouse.drag.active
                                NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
                            }
                        }

                        MouseArea {
                            id: sliderMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            function updateFromX(posX) {
                                var ratio = Math.max(0, Math.min(1.0, posX / sliderTrack.width));
                                AudioService.setVolume(ratio * 100);
                            }

                            onPressed: mouse => updateFromX(mouse.x)
                            onPositionChanged: mouse => {
                                if (pressed) updateFromX(mouse.x);
                            }
                            onWheel: wheel => {
                                if (wheel.angleDelta.y > 0) AudioService.volumeUp();
                                else if (wheel.angleDelta.y < 0) AudioService.volumeDown();
                            }
                        }
                    }

                    // Botones de acción rápida de audio
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Rectangle {
                            Layout.fillWidth: true
                            height: 24
                            radius: 6
                            color: muteMouse.containsMouse
                                ? (AudioService.isMuted ? Qt.rgba(239/255, 68/255, 68/255, 0.2) : Qt.rgba(16/255, 185/255, 129/255, 0.15))
                                : (AudioService.isMuted ? Qt.rgba(239/255, 68/255, 68/255, 0.1) : Colors.surface)
                            border.color: AudioService.isMuted ? Colors.danger : Colors.border
                            border.width: 1

                            Row {
                                anchors.centerIn: parent
                                spacing: 4
                                Text {
                                    text: AudioService.isMuted ? "󰝟" : "󰖁"
                                    color: AudioService.isMuted ? Colors.danger : Colors.textMuted
                                    font.family: Colors.fontMono
                                    font.pixelSize: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: AudioService.isMuted ? "Reactivar" : "Silenciar"
                                    color: AudioService.isMuted ? Colors.danger : Colors.text
                                    font.family: Colors.fontSans
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: muteMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: AudioService.toggleMute()
                            }
                        }

                        // Botón -5%
                        Rectangle {
                            width: 28
                            height: 24
                            radius: 6
                            color: downMouse.containsMouse ? Colors.surface : "transparent"
                            border.color: Colors.border
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "–"
                                color: Colors.text
                                font.family: Colors.fontMono
                                font.pixelSize: 11
                                font.bold: true
                            }
                            MouseArea {
                                id: downMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: AudioService.volumeDown()
                            }
                        }

                        // Botón +5%
                        Rectangle {
                            width: 28
                            height: 24
                            radius: 6
                            color: upMouse.containsMouse ? Colors.surface : "transparent"
                            border.color: Colors.border
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: "+"
                                color: Colors.text
                                font.family: Colors.fontMono
                                font.pixelSize: 11
                                font.bold: true
                            }
                            MouseArea {
                                id: upMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: AudioService.volumeUp()
                            }
                        }
                    }
                }
            }

            // ------------------------------------------
            // TARJETA DE RED Y CONECTIVIDAD
            // ------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 12
                color: Colors.surfaceElevated
                border.color: Colors.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true

                        Row {
                            spacing: 6
                            Layout.alignment: Qt.AlignVCenter

                            Text {
                                text: NetworkService.icon
                                color: NetworkService.isConnected ? Colors.primary : Colors.danger
                                font.family: Colors.fontMono
                                font.pixelSize: 14
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: NetworkService.isWifi ? "Red Wi-Fi" : "Conexión Ethernet"
                                color: Colors.text
                                font.family: Colors.fontSans
                                font.pixelSize: 11
                                font.bold: true
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Item { Layout.fillWidth: true }

                        // Estado de conexión limpio sin puntos artificiales
                        Text {
                            text: NetworkService.isConnected ? "Conectado" : "Desconectado"
                            color: NetworkService.isConnected ? Colors.primary : Colors.danger
                            font.family: Colors.fontSans
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }

                    // Caja de visualización de IP con botón de copiar
                    Rectangle {
                        Layout.fillWidth: true
                        height: 34
                        radius: 8
                        color: Colors.surface
                        border.color: root.ipCopiedFeedback ? Colors.primary : Colors.border
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 6

                            ColumnLayout {
                                spacing: 1
                                Layout.fillWidth: true

                                Text {
                                    text: "DIRECCIÓN IP LOCAL"
                                    color: Colors.textDim
                                    font.family: Colors.fontMono
                                    font.pixelSize: 8
                                    font.letterSpacing: 0.5
                                }

                                Text {
                                    text: NetworkService.ipAddress
                                    color: Colors.text
                                    font.family: Colors.fontMono
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }


                            // Botón interactivo de copiar
                            Rectangle {
                                width: root.ipCopiedFeedback ? 84 : 76
                                height: 24
                                radius: 6
                                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                                color: root.ipCopiedFeedback
                                    ? Qt.rgba(16/255, 185/255, 129/255, 0.25)
                                    : (copyMouse.containsMouse ? Colors.surfaceElevated : Colors.surface)
                                border.color: root.ipCopiedFeedback ? Colors.primary : Colors.border
                                border.width: 1

                                Behavior on width { NumberAnimation { duration: 140 } }
                                Behavior on color { ColorAnimation { duration: 120 } }
                                Behavior on border.color { ColorAnimation { duration: 120 } }

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Text {
                                        text: root.ipCopiedFeedback ? "󰄬" : "󰆏"
                                        color: root.ipCopiedFeedback ? Colors.primary : Colors.text
                                        font.family: Colors.fontMono
                                        font.pixelSize: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Text {
                                        text: root.ipCopiedFeedback ? "¡Copiada!" : "Copiar"
                                        color: root.ipCopiedFeedback ? Colors.primary : Colors.text
                                        font.family: Colors.fontSans
                                        font.pixelSize: 9
                                        font.bold: root.ipCopiedFeedback
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }

                                MouseArea {
                                    id: copyMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: NetworkService.copyIp()
                                }
                            }
                        }
                    }

                    // Información de interfaz y puerta de enlace
                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: NetworkService.interfaceName ? ("Interfaz: " + NetworkService.interfaceName) : "Sin interfaz"
                            color: Colors.textDim
                            font.family: Colors.fontMono
                            font.pixelSize: 9
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: NetworkService.gateway ? ("Gateway: " + NetworkService.gateway) : ""
                            color: Colors.textDim
                            font.family: Colors.fontMono
                            font.pixelSize: 9
                        }
                    }
                }
            }
        }

        // ==========================================
        // 3. FILA DE HARDWARE TELEMETRY: CPU & RAM (BARRAS VISUALES)
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 88
            spacing: 10

            // ------------------------------------------
            // GAUGE VISUAL DE CPU
            // ------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 12
                color: Colors.surfaceElevated
                border.color: SysInfoService.cpuAlert ? Colors.danger : Colors.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true

                        Row {
                            spacing: 6
                            Text {
                                text: SysInfoService.cpuIcon
                                color: SysInfoService.cpuAlert ? Colors.danger : Colors.primary
                                font.family: Colors.fontMono
                                font.pixelSize: 13
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: "Procesador (CPU)"
                                color: Colors.text
                                font.family: Colors.fontSans
                                font.pixelSize: 11
                                font.bold: true
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: SysInfoService.cpuPercent + "%"
                            color: SysInfoService.cpuAlert ? Colors.danger : Colors.text
                            font.family: Colors.fontMono
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }

                    // Barra de progreso visual CPU
                    Rectangle {
                        Layout.fillWidth: true
                        height: 8
                        radius: 4
                        color: Colors.surface
                        border.color: Colors.border
                        border.width: 1

                        Rectangle {
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            width: Math.max(0, Math.min(parent.width, parent.width * (SysInfoService.cpuPercent / 100.0)))
                            radius: 4
                            color: SysInfoService.cpuAlert ? Colors.danger : Colors.primary

                            Behavior on width {
                                NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
                            }
                        }
                    }

                    Text {
                        text: SysInfoService.cpuAlert ? "Carga de trabajo elevada" : "Carga del procesador en rango óptimo"
                        color: SysInfoService.cpuAlert ? Colors.danger : Colors.textDim
                        font.family: Colors.fontSans
                        font.pixelSize: 9
                    }
                }
            }

            // ------------------------------------------
            // GAUGE VISUAL DE RAM
            // ------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 12
                color: Colors.surfaceElevated
                border.color: SysInfoService.ramAlert ? Colors.danger : Colors.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true

                        Row {
                            spacing: 6
                            Text {
                                text: SysInfoService.ramIcon
                                color: SysInfoService.ramAlert ? Colors.danger : Colors.primary
                                font.family: Colors.fontMono
                                font.pixelSize: 13
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: "Memoria RAM"
                                color: Colors.text
                                font.family: Colors.fontSans
                                font.pixelSize: 11
                                font.bold: true
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: SysInfoService.ramUsedGB + " / " + SysInfoService.ramTotalGB + " GB"
                            color: SysInfoService.ramAlert ? Colors.danger : Colors.text
                            font.family: Colors.fontMono
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }

                    // Barra de progreso visual RAM
                    Rectangle {
                        Layout.fillWidth: true
                        height: 8
                        radius: 4
                        color: Colors.surface
                        border.color: Colors.border
                        border.width: 1

                        Rectangle {
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            width: Math.max(0, Math.min(parent.width, parent.width * (SysInfoService.ramPercent / 100.0)))
                            radius: 4
                            color: SysInfoService.ramAlert ? Colors.danger : Colors.primary

                            Behavior on width {
                                NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
                            }
                        }
                    }

                    Text {
                        text: "Uso actual: " + SysInfoService.ramPercent + "% de memoria disponible"
                        color: Colors.textDim
                        font.family: Colors.fontSans
                        font.pixelSize: 9
                    }
                }
            }
        }

        // ==========================================
        // 4. ACCIONES RÁPIDAS DEL SISTEMA
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            // Toggle No Molestar (DND)
            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 8
                color: NotificationService.dndEnabled
                    ? Qt.rgba(239/255, 68/255, 68/255, 0.15)
                    : (dndMouse.containsMouse ? Colors.surfaceElevated : Colors.surface)
                border.color: NotificationService.dndEnabled ? Colors.danger : Colors.border
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        text: NotificationService.dndEnabled ? "󰂛" : "󰂚"
                        color: NotificationService.dndEnabled ? Colors.danger : Colors.primary
                        font.family: Colors.fontMono
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: NotificationService.dndEnabled ? "No Molestar: Activo" : "Silenciar Notificaciones"
                        color: Colors.text
                        font.family: Colors.fontSans
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: dndMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NotificationService.toggleDnd()
                }
            }

            // Atajo a Captura de Pantalla
            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 8
                color: capMouse.containsMouse ? Colors.surfaceElevated : Colors.surface
                border.color: Colors.border
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        text: "󰹑"
                        color: Colors.primary
                        font.family: Colors.fontMono
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: "Tomar Captura"
                        color: Colors.text
                        font.family: Colors.fontSans
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: capMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.closeRequested();
                        SwayService.exec("captura.sh");
                    }
                }
            }

            // Atajo a Grabación de Pantalla
            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 8
                color: RecordingService.isRecording
                    ? Qt.rgba(239/255, 68/255, 68/255, 0.2)
                    : (recMouse.containsMouse ? Colors.surfaceElevated : Colors.surface)
                border.color: RecordingService.isRecording ? Colors.danger : Colors.border
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        text: RecordingService.isRecording ? "󰈈" : "󰕧"
                        color: RecordingService.isRecording ? Colors.danger : Colors.primary
                        font.family: Colors.fontMono
                        font.pixelSize: 12
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: RecordingService.isRecording ? "Detener Grabación" : "Grabar Pantalla"
                        color: Colors.text
                        font.family: Colors.fontSans
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: recMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.closeRequested();
                        SwayService.exec("grabador.sh");
                    }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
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
                color: Colors.primaryGlow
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
                    text: Colors.isAurora ? "Centro de control" : "CENTRO DE CONTROL & TELEMETRÍA"
                    color: Colors.text
                    font.family: Colors.fontSans
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: Colors.isAurora ? 0.0 : 0.5
                }

                Text {
                    text: "Estado del sistema, conectividad y control en tiempo real"
                    color: Colors.textDim
                    font.family: Colors.fontSans
                    font.pixelSize: 10
                }
            }

            Item { Layout.fillWidth: true }

            PanelCloseButton {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                size: 26
                circular: true
                onClicked: root.closeRequested()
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
                radius: Colors.isAurora ? Colors.radiusLg : 12
                color: Colors.isAurora ? Colors.surfaceCard : Colors.surfaceElevated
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
                            text: AudioService.isMuted ? (Colors.isAurora ? "Silenciado" : "SILENCIADO") : (AudioService.volume + "%")
                            color: AudioService.isMuted ? Colors.danger : Colors.primary
                            font.family: (AudioService.isMuted && Colors.isAurora) ? Colors.fontSans : Colors.fontMono
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }

                    ControlSlider {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 22
                        value: AudioService.isMuted ? 0 : AudioService.volume
                        from: 0
                        to: 100
                        danger: AudioService.isMuted
                        onMoved: newValue => AudioService.setVolume(newValue)
                        onWheelStep: delta => {
                            if (delta > 0) AudioService.volumeUp();
                            else AudioService.volumeDown();
                        }
                    }

                    // Botones de acción rápida de audio
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        ActionPillButton {
                            Layout.fillWidth: true
                            implicitHeight: 24
                            height: 24
                            radius: 6
                            icon: AudioService.isMuted ? "󰝟" : "󰖁"
                            label: AudioService.isMuted ? "Reactivar" : "Silenciar"
                            iconSize: 10
                            active: AudioService.isMuted
                            danger: AudioService.isMuted
                            onClicked: AudioService.toggleMute()
                        }

                        ActionPillButton {
                            width: 28
                            height: 24
                            implicitHeight: 24
                            radius: 6
                            label: "–"
                            labelSize: 11
                            boldLabel: true
                            onClicked: AudioService.volumeDown()
                        }

                        ActionPillButton {
                            width: 28
                            height: 24
                            implicitHeight: 24
                            radius: 6
                            label: "+"
                            labelSize: 11
                            boldLabel: true
                            onClicked: AudioService.volumeUp()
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
                radius: Colors.isAurora ? Colors.radiusLg : 12
                color: Colors.isAurora ? Colors.surfaceCard : Colors.surfaceElevated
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
                        color: Colors.isAurora ? Colors.surfacePill : Colors.surface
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
                                    text: Colors.isAurora ? "Dirección IP local" : "DIRECCIÓN IP LOCAL"
                                    color: Colors.textDim
                                    font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                                    font.pixelSize: Colors.isAurora ? 9 : 8
                                    font.letterSpacing: Colors.isAurora ? 0.0 : 0.5
                                }

                                Text {
                                    text: NetworkService.ipAddress
                                    color: Colors.text
                                    font.family: Colors.fontMono
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }

                            ActionPillButton {
                                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                                width: root.ipCopiedFeedback ? 84 : 76
                                height: 24
                                implicitHeight: 24
                                radius: 6
                                icon: root.ipCopiedFeedback ? "󰄬" : "󰆏"
                                label: root.ipCopiedFeedback ? "¡Copiada!" : "Copiar"
                                iconSize: 10
                                labelSize: 9
                                boldLabel: root.ipCopiedFeedback
                                active: root.ipCopiedFeedback
                                onClicked: NetworkService.copyIp()

                                Behavior on width { NumberAnimation { duration: 140 } }
                            }
                        }
                    }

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
        // 3. FILA DE HARDWARE TELEMETRY: CPU & RAM
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 88
            spacing: 10

            ProgressGaugeCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon: SysInfoService.cpuIcon
                title: "Procesador (CPU)"
                valueText: SysInfoService.cpuPercent + "%"
                subtitle: SysInfoService.cpuAlert ? "Carga de trabajo elevada" : "Carga del procesador en rango óptimo"
                progress: SysInfoService.cpuPercent / 100.0
                alert: SysInfoService.cpuAlert
            }

            ProgressGaugeCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon: SysInfoService.ramIcon
                title: "Memoria RAM"
                valueText: SysInfoService.ramUsedGB + " / " + SysInfoService.ramTotalGB + " GB"
                subtitle: "Uso actual: " + SysInfoService.ramPercent + "% de memoria disponible"
                progress: SysInfoService.ramPercent / 100.0
                alert: SysInfoService.ramAlert
            }
        }

        // ==========================================
        // 4. ACCIONES RÁPIDAS DEL SISTEMA
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ActionPillButton {
                Layout.fillWidth: true
                icon: NotificationService.dndEnabled ? "󰂛" : "󰂚"
                label: NotificationService.dndEnabled ? "No Molestar: Activo" : "Silenciar Notificaciones"
                active: NotificationService.dndEnabled
                danger: NotificationService.dndEnabled
                onClicked: NotificationService.toggleDnd()
            }

            ActionPillButton {
                Layout.fillWidth: true
                icon: "󰹑"
                label: "Tomar Captura"
                onClicked: {
                    root.closeRequested();
                    SwayService.exec("captura.sh");
                }
            }

            ActionPillButton {
                Layout.fillWidth: true
                icon: RecordingService.isRecording ? "󰈈" : "󰕧"
                label: RecordingService.isRecording ? "Detener Grabación" : "Grabar Pantalla"
                active: RecordingService.isRecording
                danger: RecordingService.isRecording
                onClicked: {
                    root.closeRequested();
                    SwayService.exec("grabador.sh");
                }
            }
        }

        // ==========================================
        // 5. SELECTOR DE TEMA / APARIENCIA
        // ==========================================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            radius: Colors.isAurora ? Colors.radiusLg : 10
            color: Colors.isAurora ? Colors.surfaceCard : Colors.surfaceElevated
            border.color: Colors.border
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8
                spacing: 8

                Text {
                    text: "Tema"
                    color: Colors.textMuted
                    font.family: Colors.fontSans
                    font.pixelSize: 10
                    font.weight: Font.Medium
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                Row {
                    spacing: 5
                    Layout.alignment: Qt.AlignVCenter

                    Repeater {
                        model: ThemeService.themesList

                        Rectangle {
                            id: themeChip
                            required property var modelData
                            readonly property bool isCurrent: ThemeService.currentTheme === modelData.id

                            height: 24
                            width: chipRow.implicitWidth + 16
                            radius: Colors.radiusSm
                            clip: true
                            color: isCurrent
                                ? Colors.primaryGlow
                                : (chipMouse.containsMouse ? Colors.hover : Colors.surfacePill)
                            border.color: isCurrent
                                ? Colors.primary
                                : (chipMouse.containsMouse ? Colors.borderHover : Colors.border)
                            border.width: 1

                            Behavior on color { ColorAnimation { duration: 120 } }
                            Behavior on border.color { ColorAnimation { duration: 120 } }

                            AuroraSweepOverlay {
                                id: chipSweep
                            }

                            Row {
                                id: chipRow
                                anchors.centerIn: parent
                                spacing: 5

                                Text {
                                    text: themeChip.modelData.icon
                                    color: themeChip.isCurrent ? Colors.primary : Colors.textMuted
                                    font.family: Colors.fontMono
                                    font.pixelSize: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: themeChip.modelData.shortName
                                    color: themeChip.isCurrent ? Colors.primary : (chipMouse.containsMouse ? Colors.text : Colors.textMuted)
                                    font.family: Colors.fontSans
                                    font.pixelSize: 10
                                    font.bold: themeChip.isCurrent
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: chipMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: chipSweep.trigger(mouseX, mouseY)
                                onClicked: ThemeService.setTheme(themeChip.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }
}

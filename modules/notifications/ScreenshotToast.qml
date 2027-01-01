import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../components"
import "../../services"

PanelWindow {
    id: toastWin

    required property var modelData
    screen: modelData

    readonly property bool shouldShow: ScreenshotService.toastVisible && ScreenshotService.toastPath !== ""
    readonly property int edgeMargin: BarStyleService.isFullBar ? 14 : (BarStyleService.isFloatingBar ? 16 : 20)

    anchors {
        bottom: true
        right: true
    }

    margins {
        bottom: toastWin.edgeMargin
        right: toastWin.edgeMargin
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: 0

    implicitWidth: 320
    implicitHeight: 200
    color: "transparent"

    visible: shouldShow || toastCard.opacity > 0.01

    mask: Region {
        item: toastWin.shouldShow ? toastCard : null
    }

    Rectangle {
        id: toastCard
        anchors.fill: parent
        color: Colors.surface
        border.color: cardMouse.containsMouse ? Colors.primary : Colors.borderPanel
        border.width: 1
        radius: BarStyleService.panelRadius
        clip: true

        property real slideOffset: toastWin.shouldShow ? 0 : AnimationService.notifSlideDistance

        opacity: toastWin.shouldShow ? 1.0 : 0.0
        scale: cardMouse.pressed ? 0.97 : (cardMouse.containsMouse ? 1.02 : 1.0)

        transform: Translate {
            y: toastCard.slideOffset
        }

        Behavior on opacity {
            NumberAnimation {
                duration: toastWin.shouldShow ? AnimationService.notifEnterDuration : AnimationService.notifExitDuration
                easing.type: toastWin.shouldShow ? Easing.OutCubic : Easing.InQuad
            }
        }
        Behavior on slideOffset {
            NumberAnimation {
                duration: toastWin.shouldShow ? AnimationService.notifEnterDuration : AnimationService.notifExitDuration
                easing.type: toastWin.shouldShow ? AnimationService.expandEasing : AnimationService.collapseEasing
                easing.overshoot: toastWin.shouldShow ? AnimationService.overshoot : 1.0
            }
        }
        Behavior on radius {
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation {
                duration: cardMouse.pressed ? 60 : 150
                easing.type: Easing.OutBack
                easing.overshoot: 1.15
            }
        }

        Behavior on border.color { ColorAnimation { duration: 140 } }

        // Marcas CAD decorativas (solo en tema Obsidian)
        CadCornerMarks {
            markSize: 4
            markColor: Colors.primary
            opacity: 0.35
            visible: !Colors.isAurora
        }

        DotMatrixBackground {
            spacing: 24
            dotOpacity: 0.02
        }

        AuroraMistBackground {}

        // Clic en la tarjeta: Clic izquierdo -> Editar en Satty | Rueda del ratón (clic o scroll) -> Cerrar toast
        MouseArea {
            id: cardMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onEntered: ScreenshotService.pauseTimer()
            onExited: ScreenshotService.resumeTimer()
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    ScreenshotService.editScreenshot(ScreenshotService.toastPath);
                } else if (mouse.button === Qt.MiddleButton) {
                    ScreenshotService.hideToast();
                }
            }
            onWheel: (wheel) => {
                ScreenshotService.hideToast();
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 0
            spacing: 7

            // Vista previa de la captura (ocupa el centro)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                Layout.topMargin: 8
                radius: Colors.radiusSm
                color: Colors.mediaBg
                border.color: cardMouse.containsMouse ? Colors.borderEmerald : Colors.border
                border.width: 1
                clip: true

                Behavior on border.color { ColorAnimation { duration: 140 } }

                Image {
                    anchors.fill: parent
                    anchors.margins: 4
                    source: ScreenshotService.toastPath !== "" ? ("file://" + ScreenshotService.toastPath) : ""
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                    cache: false
                }
            }

            // Barra de acciones rápidas (OCR, QR)
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                Layout.bottomMargin: 8
                spacing: 8
                z: 5

                // Botón OCR
                Rectangle {
                    height: 26
                    Layout.fillWidth: true
                    radius: Colors.radiusSm
                    color: ocrMouse.containsMouse ? Colors.hover : Colors.surfacePill
                    border.color: ocrMouse.containsMouse ? Colors.secondary : Colors.border
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "󰐳"
                            color: Colors.secondary
                            font.family: Colors.fontMono
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "OCR"
                            color: Colors.text
                            font.family: Colors.fontSans
                            font.pixelSize: 10
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: ocrMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ScreenshotService.ocrScreenshot(ScreenshotService.toastPath)
                    }
                }

                // Botón QR
                Rectangle {
                    height: 26
                    Layout.fillWidth: true
                    radius: Colors.radiusSm
                    color: qrMouse.containsMouse ? Colors.hover : Colors.surfacePill
                    border.color: qrMouse.containsMouse ? Colors.info : Colors.border
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: "󰐲"
                            color: Colors.info
                            font.family: Colors.fontMono
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "QR"
                            color: Colors.text
                            font.family: Colors.fontSans
                            font.pixelSize: 10
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: qrMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ScreenshotService.qrScreenshot(ScreenshotService.toastPath)
                    }
                }
            }
        }

        // Micro-barra de cuenta regresiva inferior
        Rectangle {
            id: progressBar
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            height: 1.5
            color: Colors.primary
            opacity: 0.6
            width: toastCard.width

            NumberAnimation {
                id: progressAnim
                target: progressBar
                property: "width"
                from: toastCard.width
                to: 0
                duration: 3500
                running: toastWin.shouldShow
                paused: cardMouse.containsMouse
            }
        }
    }
}

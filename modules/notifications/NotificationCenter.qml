import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import "../../theme"
import "../../components"
import "../../services"

Item {
    id: notifRoot
    signal closeRequested()

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // ==========================================
        // CABECERA: Título, Contador, DND y Limpiar
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                width: 5
                height: 5
                radius: 2.5
                color: NotificationService.dndEnabled ? Colors.danger : Colors.primary
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: Colors.isAurora ? "Notificaciones" : "CENTRO DE NOTIFICACIONES"
                color: Colors.text
                font.family: Colors.fontSans
                font.pixelSize: 12
                font.bold: true
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                height: 18
                width: notifCountRow.implicitWidth + 12
                radius: 9
                color: NotificationService.notificationList.length > 0 ? Colors.primaryGlow : Colors.surfacePill
                border.color: NotificationService.notificationList.length > 0 ? Colors.primary : Colors.border
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                Row {
                    id: notifCountRow
                    anchors.centerIn: parent
                    spacing: 3

                    Text {
                        text: NotificationService.notificationList.length.toString()
                        color: NotificationService.notificationList.length > 0 ? Colors.primary : Colors.textDim
                        font.family: Colors.fontMono
                        font.pixelSize: 9
                        font.bold: true
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: Colors.isAurora ? "activas" : "ACTIVAS"
                        color: NotificationService.notificationList.length > 0 ? Colors.primary : Colors.textDim
                        font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                        font.pixelSize: 9
                        font.bold: !Colors.isAurora
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Item { Layout.fillWidth: true }

            ActionPillButton {
                Layout.alignment: Qt.AlignVCenter
                compact: true
                fitContent: true
                icon: NotificationService.dndEnabled ? "󰂛" : "󰂚"
                label: NotificationService.dndEnabled ? (Colors.isAurora ? "Silenciado" : "SILENCIADO") : (Colors.isAurora ? "No molestar" : "DND")
                active: NotificationService.dndEnabled
                danger: NotificationService.dndEnabled
                onClicked: NotificationService.toggleDnd()
            }

            ActionPillButton {
                Layout.alignment: Qt.AlignVCenter
                visible: NotificationService.notificationList.length > 0
                compact: true
                fitContent: true
                danger: true
                icon: "󰎟"
                label: Colors.isAurora ? "Limpiar" : "LIMPIAR"
                onClicked: NotificationService.clearAllNotifications()
            }

            PanelCloseButton {
                Layout.alignment: Qt.AlignVCenter
                size: 24
                circular: false
                dangerHover: false
                onClicked: notifRoot.closeRequested()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Colors.border
        }

        // ==========================================
        // LISTA DE NOTIFICACIONES O ESTADO VACÍO
        // ==========================================
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Item {
                anchors.fill: parent
                visible: NotificationService.notificationList.length === 0

                Column {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "󰂚"
                        font.family: Colors.fontMono
                        font.pixelSize: 28
                        color: Colors.textDim
                        opacity: 0.4
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Colors.isAurora ? "Bandeja de entrada vacía" : "[ BANDEJA DE ENTRADA VACÍA ]"
                        color: Colors.textDim
                        font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                        font.pixelSize: 11
                        font.bold: true
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "No hay notificaciones pendientes en el sistema"
                        color: Colors.textDim
                        font.family: Colors.fontSans
                        font.pixelSize: 10
                        opacity: 0.7
                    }
                }
            }

            ListView {
                id: notifList
                anchors.fill: parent
                clip: true
                spacing: 8
                visible: NotificationService.notificationList.length > 0
                model: NotificationService.notificationList

                delegate: NotificationCard {
                    required property var modelData
                    required property int index

                    width: notifList.width
                    notification: modelData
                    itemIndex: index

                    onActivated: notif => NotificationService.activateNotification(notif)
                    onDismissed: (idx, notifId) => {
                        if (notifId >= 0) {
                            NotificationService.dismissNotificationById(notifId);
                        } else {
                            NotificationService.dismissNotification(idx);
                        }
                    }
                    onActionInvoked: (notifId, identifier) => NotificationService.invokeAction(notifId, identifier)
                    onImageClicked: notif => {
                        if (notif && notif.image && (notif.image.includes("Screenshot") || notif.image.includes(".png"))) {
                            ScreenshotService.editScreenshot(notif.image.replace(/^file:\/\//, ""));
                        } else {
                            NotificationService.activateNotification(notif);
                        }
                    }
                }
            }
        }
    }
}

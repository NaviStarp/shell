import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../theme"
import "../../../services"

Item {
    id: notifBanner

    property bool active: false
    property var displayNotif: null

    Component.onCompleted: {
        if (NotificationService.incomingNotification) {
            notifBanner.displayNotif = NotificationService.incomingNotification;
        }
    }

    Connections {
        target: NotificationService
        function onIncomingNotificationChanged() {
            if (NotificationService.incomingNotification) {
                notifBanner.displayNotif = NotificationService.incomingNotification;
            }
        }
    }

    anchors.fill: parent
    visible: opacity > 0.01
    opacity: active ? 1.0 : 0.0
    scale: active ? (bannerMouse.pressed ? 0.98 : 1.0) : 0.96

    Behavior on opacity {
        NumberAnimation {
            duration: notifBanner.active ? AnimationService.contentFadeInDuration : AnimationService.contentFadeOutDuration
            easing.type: notifBanner.active ? AnimationService.expandEasing : AnimationService.collapseEasing
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: notifBanner.active ? AnimationService.contentFadeInDuration : AnimationService.contentFadeOutDuration
            easing.type: notifBanner.active ? AnimationService.expandEasing : AnimationService.collapseEasing
        }
    }

    MouseArea {
        id: bannerMouse
        anchors.fill: parent
        enabled: notifBanner.active
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: NotificationService.pauseIncomingTimer()
        onExited: NotificationService.resumeIncomingTimer()
        onClicked: mouse => {
            if (!notifBanner.displayNotif) return;
            if (mouse.button === Qt.RightButton || mouse.button === Qt.MiddleButton) {
                NotificationService.dismissNotificationById(notifBanner.displayNotif.id);
            } else {
                NotificationService.activateNotification(notifBanner.displayNotif);
            }
        }
        onWheel: wheel => {
            if (notifBanner.displayNotif) {
                NotificationService.dismissNotificationById(notifBanner.displayNotif.id);
            }
        }
    }

    RowLayout {
        id: notifBannerLayout
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 8
        spacing: 8

        Rectangle {
            width: 20
            height: 20
            radius: 4
            color: Colors.mediaBg
            border.color: Colors.border
            border.width: 1
            Layout.alignment: Qt.AlignVCenter

            Image {
                id: notifBannerIcon
                anchors.fill: parent
                anchors.margins: 2
                source: {
                    if (!notifBanner.displayNotif || !notifBanner.displayNotif.appIcon) return "";
                    var p = Quickshell.iconPath(notifBanner.displayNotif.appIcon, true);
                    return p ? p : "";
                }
                visible: source !== ""
                fillMode: Image.PreserveAspectFit
            }

            Text {
                anchors.centerIn: parent
                text: "󰂚"
                visible: !notifBannerIcon.visible
                color: Colors.primary
                font.family: Colors.fontMono
                font.pixelSize: 11
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            RowLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: {
                        if (!notifBanner.displayNotif) return "";
                        var name = notifBanner.displayNotif.appName || "Sistema";
                        return Colors.isAurora ? name : name.toUpperCase();
                    }
                    color: Colors.primary
                    font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                    font.pixelSize: Colors.isAurora ? 10 : 9
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                    textFormat: Text.PlainText
                }

                Text {
                    text: "·"
                    color: Colors.textDim
                    font.family: Colors.fontMono
                    font.pixelSize: 9
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: notifBanner.displayNotif ? (notifBanner.displayNotif.summary || "") : ""
                    color: Colors.text
                    font.family: Colors.fontSans
                    font.pixelSize: 11
                    font.bold: true
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    textFormat: Text.PlainText
                }
            }

            Text {
                visible: text !== ""
                text: notifBanner.displayNotif ? (notifBanner.displayNotif.body || "") : ""
                color: Colors.textMuted
                font.family: Colors.fontSans
                font.pixelSize: 10
                elide: Text.ElideRight
                Layout.fillWidth: true
                textFormat: Text.PlainText
            }
        }
    }
}

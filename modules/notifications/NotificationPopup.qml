import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../components"
import "../../services"

Rectangle {
    id: popup

    property bool active: false
    property var displayNotif: null
    readonly property bool isInteractive: visible && opacity > 0.1

    Component.onCompleted: {
        if (NotificationService.incomingNotification) {
            popup.displayNotif = NotificationService.incomingNotification;
        }
    }

    Connections {
        target: NotificationService
        function onIncomingNotificationChanged() {
            if (NotificationService.incomingNotification) {
                popup.displayNotif = NotificationService.incomingNotification;
            }
        }
    }

    readonly property string resolvedIcon: {
        if (!popup.displayNotif) return "";
        var iconName = popup.displayNotif.appIcon || "";
        if (iconName !== "") {
            var p = Quickshell.iconPath(iconName, true);
            if (p && p !== "") return p;
        }
        var app = (popup.displayNotif.appName || "").toLowerCase().trim();
        if (app === "discord" || app === "vesktop") {
            var d = Quickshell.iconPath("discord", true) || Quickshell.iconPath("vesktop", true);
            if (d) return d;
        }
        var p2 = Quickshell.iconPath(app, true);
        if (p2 && p2 !== "") return p2;
        return "";
    }

    readonly property real baseX: BarStyleService.isSinglePill
        ? Math.round(((parent ? parent.width : 0) - width) / 2)
        : ((parent ? parent.width : 0) - width - BarStyleService.horizontalMargin)
    readonly property real baseY: BarStyleService.barBottomY + BarStyleService.panelGap

    width: BarStyleService.isSinglePill ? 380 : 360
    implicitHeight: Math.max(54, popupLayout.implicitHeight + 18)
    height: implicitHeight

    x: baseX
    y: baseY + (active ? 0 : -AnimationService.notifSlideDistance)

    radius: BarStyleService.popupRadius
    color: popupMouse.containsMouse ? Colors.surfaceElevated : Colors.surface
    border.color: popupMouse.containsMouse ? Colors.primary : Colors.borderPanel
    border.width: 1
    clip: true
    z: 12

    visible: opacity > 0.01
    opacity: active ? 1.0 : 0.0
    scale: active ? (popupMouse.pressed ? 0.985 : 1.0) : (BarStyleService.isSinglePill ? 0.94 : 0.98)

    Behavior on x {
        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
    }
    Behavior on y {
        NumberAnimation {
            duration: popup.active ? AnimationService.notifEnterDuration : AnimationService.notifExitDuration
            easing.type: popup.active ? AnimationService.expandEasing : AnimationService.collapseEasing
            easing.overshoot: popup.active ? AnimationService.overshoot : 1.0
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: popup.active ? AnimationService.notifEnterDuration : AnimationService.notifExitDuration
            easing.type: popup.active ? Easing.OutCubic : Easing.InQuad
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: popup.active ? AnimationService.notifEnterDuration : AnimationService.notifExitDuration
            easing.type: popup.active ? AnimationService.expandEasing : AnimationService.collapseEasing
        }
    }
    Behavior on radius {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 120 } }

    DotMatrixBackground {
        spacing: 24
        dotOpacity: 0.02
    }

    AuroraMistBackground {}

    // Acento lateral en estilos de barra ancha / línea especular en cápsula
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        width: 2
        radius: 1
        color: Colors.primary
        visible: BarStyleService.isLargeBar
        opacity: 0.85
    }

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 1
        height: 1
        color: Colors.specularLine
        visible: !BarStyleService.isLargeBar
    }

    MouseArea {
        id: popupMouse
        anchors.fill: parent
        enabled: popup.active
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        z: 1

        onEntered: NotificationService.pauseIncomingTimer()
        onExited: NotificationService.resumeIncomingTimer()
        onClicked: mouse => {
            if (!popup.displayNotif) return;
            if (mouse.button === Qt.RightButton || mouse.button === Qt.MiddleButton) {
                NotificationService.dismissNotificationById(popup.displayNotif.id);
            } else {
                NotificationService.activateNotification(popup.displayNotif);
            }
        }
        onWheel: wheel => {
            if (popup.displayNotif) {
                NotificationService.dismissNotificationById(popup.displayNotif.id);
            }
        }
    }

    RowLayout {
        id: popupLayout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: BarStyleService.isLargeBar ? 14 : 12
        anchors.rightMargin: 10
        spacing: 10
        z: 2

        Rectangle {
            width: 28
            height: 28
            radius: 6
            color: Colors.mediaBg
            border.color: Colors.border
            border.width: 1
            Layout.alignment: Qt.AlignVCenter

            Image {
                anchors.fill: parent
                anchors.margins: 3
                source: popup.resolvedIcon
                visible: popup.resolvedIcon !== ""
                fillMode: Image.PreserveAspectFit
            }

            Text {
                anchors.centerIn: parent
                text: "󰂚"
                visible: popup.resolvedIcon === ""
                color: Colors.primary
                font.family: Colors.fontMono
                font.pixelSize: 13
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: {
                        if (!popup.displayNotif) return "";
                        var name = popup.displayNotif.appName || "Sistema";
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
                    text: popup.displayNotif ? (popup.displayNotif.time || "") : ""
                    color: Colors.textDim
                    font.family: Colors.fontMono
                    font.pixelSize: 9
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 18
                    height: 18
                    radius: Colors.radiusSm
                    color: closePopupMouse.containsMouse ? Colors.dangerSurface : "transparent"
                    border.color: closePopupMouse.containsMouse ? Colors.danger : "transparent"
                    border.width: 1
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        anchors.centerIn: parent
                        text: "󰅖"
                        color: closePopupMouse.containsMouse ? Colors.danger : Colors.textDim
                        font.family: Colors.fontMono
                        font.pixelSize: 9
                    }

                    MouseArea {
                        id: closePopupMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (popup.displayNotif) {
                                NotificationService.dismissNotificationById(popup.displayNotif.id);
                            }
                        }
                    }
                }
            }

            Text {
                visible: text !== ""
                text: popup.displayNotif ? (popup.displayNotif.summary || "") : ""
                color: Colors.text
                font.family: Colors.fontSans
                font.pixelSize: 11
                font.bold: true
                elide: Text.ElideRight
                Layout.fillWidth: true
                textFormat: Text.PlainText
            }

            Text {
                visible: text !== ""
                text: popup.displayNotif ? (popup.displayNotif.body || "") : ""
                color: Colors.textMuted
                font.family: Colors.fontSans
                font.pixelSize: 10
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                textFormat: Text.PlainText
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../components"
import "../../services"
import "../launcher"
import "../clipboard"
import "../wallpaper"
import "../power"
import "../calendar"
import "../notifications"
import "../control"

Rectangle {
    id: centerPill

    property var barWindow: null

    readonly property string activeModule: barWindow ? barWindow.activeModule : ""
    readonly property bool isExpanded: activeModule !== ""
    readonly property bool isShowingNotif: NotificationService.incomingNotification !== null && !isExpanded
    readonly property bool isRecording: RecordingService.isRecording && !isExpanded

    function formatRecordingTime(secs) {
        var m = Math.floor(secs / 60);
        var s = secs % 60;
        var mm = m < 10 ? "0" + m : m.toString();
        var ss = s < 10 ? "0" + s : s.toString();
        return mm + ":" + ss;
    }

    property var currentTime: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: centerPill.currentTime = new Date()
    }

    property real targetX: parent ? Math.round((parent.width - width) / 2) : 0
    property real targetY: 8

    x: targetX
    y: targetY

    Behavior on y {
        NumberAnimation {
            duration: centerPill.isExpanded ? AnimationService.expandDuration : AnimationService.collapseDuration
            easing.type: centerPill.isExpanded ? AnimationService.expandEasing : AnimationService.collapseEasing
            easing.overshoot: AnimationService.overshoot
        }
    }

    // Resting dimensions (Clock Pill)
    readonly property int idleW: clockRow.implicitWidth + 24
    readonly property int idleH: 32

    // Target dimensions for morphing
    readonly property int targetW: {
        if (isExpanded) {
            switch (activeModule) {
                case "launcher":      return 700;
                case "clipboard":     return 720;
                case "wallpaper":     return 970;
                case "power":         return 620;
                case "calendar":      return 320;
                case "notifications": return 600;
                case "control":       return 620;
                default:              return idleW;
            }
        } else if (isRecording) {
            return 240;
        } else if (isShowingNotif) {
            return 380;
        } else {
            return idleW;
        }
    }

    readonly property int targetH: {
        if (isExpanded) {
            switch (activeModule) {
                case "launcher":      return 440;
                case "clipboard":     return 440;
                case "wallpaper":     return 380;
                case "power":         return 136;
                case "calendar":      return 270;
                case "notifications": return 460;
                case "control":       return 320;
                default:              return idleH;
            }
        } else if (isRecording) {
            return 32;
        } else if (isShowingNotif) {
            return 36;
        } else {
            return idleH;
        }
    }

    width: targetW
    height: targetH

    radius: isExpanded ? 12 : (height / 2)

    color: isExpanded
        ? Colors.surface
        : (isRecording
            ? (recMouse.containsMouse ? Qt.rgba(0.937, 0.267, 0.267, 0.20) : Qt.rgba(0.937, 0.267, 0.267, 0.12))
            : (isShowingNotif
                ? Colors.surfaceElevated
                : (clockMouse.containsMouse ? Colors.surfaceElevated : (BarStyleService.isBarUnified ? "transparent" : Colors.surface))))

    border.color: isExpanded
        ? Colors.borderEmerald
        : (isRecording
            ? Colors.danger
            : (isShowingNotif
                ? Colors.primary
                : (clockMouse.containsMouse ? Colors.borderEmerald : (BarStyleService.isBarUnified ? "transparent" : Colors.border))))
    border.width: (BarStyleService.isBarUnified && !isExpanded && !isRecording && !isShowingNotif && !clockMouse.containsMouse) ? 0 : 1

    clip: true
    z: isExpanded ? 10 : 2

    Behavior on width {
        NumberAnimation {
            duration: centerPill.isExpanded ? AnimationService.expandWidthDuration : ((centerPill.isShowingNotif || centerPill.isRecording) ? 240 : AnimationService.collapseDuration)
            easing.type: centerPill.isExpanded ? AnimationService.expandEasing : ((centerPill.isShowingNotif || centerPill.isRecording) ? Easing.OutCubic : AnimationService.collapseEasing)
            easing.overshoot: centerPill.isExpanded ? AnimationService.overshoot : 1.0
        }
    }
    Behavior on height {
        NumberAnimation {
            duration: centerPill.isExpanded ? AnimationService.expandHeightDuration : ((centerPill.isShowingNotif || centerPill.isRecording) ? 240 : AnimationService.collapseDuration)
            easing.type: centerPill.isExpanded ? AnimationService.expandEasing : ((centerPill.isShowingNotif || centerPill.isRecording) ? Easing.OutCubic : AnimationService.collapseEasing)
            easing.overshoot: centerPill.isExpanded ? AnimationService.overshoot : 1.0
        }
    }
    Behavior on radius {
        NumberAnimation {
            duration: centerPill.isExpanded ? AnimationService.expandDuration : AnimationService.collapseDuration
            easing.type: AnimationService.expandEasing
        }
    }
    Behavior on color {
        ColorAnimation { duration: 140 }
    }
    Behavior on border.color {
        ColorAnimation { duration: 140 }
    }

    DotMatrixBackground {
        spacing: 24
        dotOpacity: 0.025
        visible: opacity > 0.01
        opacity: centerPill.isExpanded ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // ----------------------------------------------------
    // 1. IDLE STATE: Clock & Date
    // ----------------------------------------------------
    Item {
        id: clockContainer
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: clockRow.implicitWidth + 24
        height: 32
        visible: opacity > 0.01
        opacity: (centerPill.isExpanded || centerPill.isShowingNotif || centerPill.isRecording) ? 0.0 : 1.0
        scale: clockMouse.pressed ? 0.96 : 1.0

        Behavior on opacity {
            NumberAnimation {
                duration: (centerPill.isExpanded || centerPill.isShowingNotif || centerPill.isRecording)
                    ? AnimationService.idleFadeOutDuration
                    : AnimationService.idleFadeInDuration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 90
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            id: clockMouse
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            enabled: !centerPill.isExpanded && !centerPill.isShowingNotif && !centerPill.isRecording
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (!barWindow) return;
                if (mouse.button === Qt.LeftButton) {
                    barWindow.toggleModule("calendar");
                } else if (mouse.button === Qt.RightButton) {
                    barWindow.toggleModule("power");
                } else if (mouse.button === Qt.MiddleButton) {
                    barWindow.toggleModule("notifications");
                }
            }
        }

        RowLayout {
            id: clockRow
            anchors.centerIn: parent
            spacing: 8

            Text {
                id: dateDisplay
                text: Qt.formatDateTime(centerPill.currentTime, "ddd d MMM")
                color: Colors.textMuted
                font.family: Colors.fontSans
                font.pixelSize: 11
                font.weight: Font.Medium
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                width: 4
                height: 4
                radius: 2
                color: Colors.primary
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    anchors.centerIn: parent
                    width: 8
                    height: 8
                    radius: 4
                    color: Colors.primaryGlow
                }
            }

            Text {
                id: timeDisplay
                text: Qt.formatDateTime(centerPill.currentTime, "hh:mm")
                color: Colors.text
                font.family: Colors.fontMono
                font.pixelSize: 12
                font.bold: true
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    // ----------------------------------------------------
    // 2. RECORDING STATE: Dynamic Island Screen Recorder
    // ----------------------------------------------------
    Item {
        id: recContainer
        anchors.fill: parent
        visible: opacity > 0.01
        opacity: centerPill.isRecording ? 1.0 : 0.0
        scale: centerPill.isRecording ? (recMouse.pressed ? 0.96 : (recMouse.containsMouse ? 1.02 : 1.0)) : 0.96

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        MouseArea {
            id: recMouse
            anchors.fill: parent
            enabled: centerPill.isRecording
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                RecordingService.stopRecording();
            }
        }

        RowLayout {
            anchors.centerIn: parent
            spacing: 8

            // Punto LED rojo parpadeante con halo de atención
            Item {
                width: 12
                height: 12
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    anchors.centerIn: parent
                    width: 12
                    height: 12
                    radius: 6
                    color: Colors.danger
                    opacity: 0.35

                    SequentialAnimation on scale {
                        loops: Animation.Infinite
                        running: centerPill.isRecording
                        NumberAnimation { to: 1.4; duration: 600; easing.type: Easing.OutSine }
                        NumberAnimation { to: 1.0; duration: 600; easing.type: Easing.InSine }
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Colors.danger

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: centerPill.isRecording
                        NumberAnimation { to: 0.3; duration: 550; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1.0; duration: 550; easing.type: Easing.InOutSine }
                    }
                }
            }

            Text {
                text: "REC"
                color: Colors.danger
                font.family: Colors.fontMono
                font.pixelSize: 11
                font.bold: true
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: centerPill.formatRecordingTime(RecordingService.elapsedSeconds)
                color: Colors.text
                font.family: Colors.fontMono
                font.pixelSize: 11
                font.bold: true
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                width: 1
                height: 10
                color: Qt.rgba(1, 1, 1, 0.15)
                Layout.alignment: Qt.AlignVCenter
            }

            Row {
                spacing: 4
                Layout.alignment: Qt.AlignVCenter

                Text {
                    text: "󰓛"
                    color: recMouse.containsMouse ? Colors.danger : Colors.textMuted
                    font.family: Colors.fontMono
                    font.pixelSize: 10
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: recMouse.containsMouse ? "FINALIZAR" : "PARAR"
                    color: recMouse.containsMouse ? Colors.danger : Colors.textMuted
                    font.family: Colors.fontMono
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 0.5
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    // ----------------------------------------------------
    // 3. INCOMING NOTIFICATION STATE: Dynamic Island Banner
    // ----------------------------------------------------
    Item {
        id: notifBanner
        anchors.fill: parent
        visible: opacity > 0.01 && !centerPill.isRecording
        opacity: (centerPill.isShowingNotif && !centerPill.isRecording) ? 1.0 : 0.0
        scale: centerPill.isShowingNotif ? (bannerMouse.pressed ? 0.98 : 1.0) : 0.96

        Behavior on opacity {
            NumberAnimation {
                duration: centerPill.isShowingNotif ? 180 : 80
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: centerPill.isShowingNotif ? 200 : 100
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            id: bannerMouse
            anchors.fill: parent
            enabled: centerPill.isShowingNotif
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton || mouse.button === Qt.MiddleButton) {
                    NotificationService.dismissNotificationById(NotificationService.incomingNotification ? NotificationService.incomingNotification.id : -1);
                } else {
                    NotificationService.activateNotification(NotificationService.incomingNotification);
                }
            }
            onWheel: wheel => {
                NotificationService.dismissNotificationById(NotificationService.incomingNotification ? NotificationService.incomingNotification.id : -1);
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
                color: "#000000"
                border.color: Colors.border
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                Image {
                    id: notifBannerIcon
                    anchors.fill: parent
                    anchors.margins: 2
                    source: {
                        if (!NotificationService.incomingNotification || !NotificationService.incomingNotification.appIcon) return "";
                        var p = Quickshell.iconPath(NotificationService.incomingNotification.appIcon, true);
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
                        text: NotificationService.incomingNotification ? (NotificationService.incomingNotification.appName || "SISTEMA").toUpperCase() : ""
                        color: Colors.primary
                        font.family: Colors.fontMono
                        font.pixelSize: 9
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
                        text: NotificationService.incomingNotification ? (NotificationService.incomingNotification.summary || "") : ""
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
                    text: NotificationService.incomingNotification ? (NotificationService.incomingNotification.body || "") : ""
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

    // ----------------------------------------------------
    // 3. EXPANDED STATE: Interactive Modules
    // ----------------------------------------------------
    Item {
        id: moduleContent
        anchors.fill: parent
        anchors.topMargin: centerPill.isExpanded ? 0 : AnimationService.contentOffsetY
        clip: true
        visible: opacity > 0.01
        opacity: centerPill.isExpanded ? 1.0 : 0.0

        Behavior on opacity {
            NumberAnimation {
                duration: centerPill.isExpanded ? AnimationService.contentFadeInDuration : AnimationService.contentFadeOutDuration
                easing.type: centerPill.isExpanded ? Easing.OutCubic : Easing.InQuad
            }
        }
        Behavior on anchors.topMargin {
            NumberAnimation {
                duration: centerPill.isExpanded ? AnimationService.expandDuration : AnimationService.collapseDuration
                easing.type: centerPill.isExpanded ? AnimationService.expandEasing : AnimationService.collapseEasing
            }
        }

        AppLauncher {
            anchors.fill: parent
            anchors.margins: 10
            visible: centerPill.activeModule === "launcher"
            onCloseRequested: if (barWindow) barWindow.activeModule = ""
        }

        Clipboard {
            anchors.fill: parent
            anchors.margins: 10
            visible: centerPill.activeModule === "clipboard"
            onCloseRequested: if (barWindow) barWindow.activeModule = ""
        }

        WallpaperPicker {
            anchors.fill: parent
            anchors.margins: 10
            visible: centerPill.activeModule === "wallpaper"
            onCloseRequested: if (barWindow) barWindow.activeModule = ""
        }

        PowerMenu {
            anchors.fill: parent
            anchors.margins: 10
            visible: centerPill.activeModule === "power"
            onCloseRequested: if (barWindow) barWindow.activeModule = ""
        }

        CalendarView {
            anchors.fill: parent
            anchors.margins: 12
            visible: centerPill.activeModule === "calendar"
            onCloseRequested: if (barWindow) barWindow.activeModule = ""
        }

        NotificationCenter {
            anchors.fill: parent
            anchors.margins: 12
            visible: centerPill.activeModule === "notifications"
            onCloseRequested: if (barWindow) barWindow.activeModule = ""
        }

        ControlCenter {
            anchors.fill: parent
            anchors.topMargin: 12
            anchors.bottomMargin: 12
            anchors.leftMargin: 14
            anchors.rightMargin: 10
            visible: centerPill.activeModule === "control"
            onCloseRequested: if (barWindow) barWindow.activeModule = ""
        }
    }
}

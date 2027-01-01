import QtQuick
import Quickshell
import "../../theme"
import "../../components"
import "../../services"
import "widgets"

Rectangle {
    id: centerPill

    property var barWindow: null

    readonly property string activeModule: barWindow ? barWindow.activeModule : ""
    readonly property bool isExpanded: activeModule !== "" && (activeModule !== "notifications" || !BarStyleService.isLargeBar)
    readonly property bool isShowingNotif: NotificationService.incomingNotification !== null && !isExpanded && BarStyleService.isThreePills
    readonly property bool isRecording: RecordingService.isRecording && !isExpanded

    function handleLauncherEscape() {
        return moduleContent.handleLauncherEscape();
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
    readonly property int idleW: clockWidget.contentWidth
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
                case "launcher":      return 460;
                case "clipboard":     return 440;
                case "wallpaper":     return 380;
                case "power":         return 136;
                case "calendar":      return 270;
                case "notifications": return 460;
                case "control":       return 374;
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

    radius: isExpanded ? BarStyleService.panelRadius : (isShowingNotif ? BarStyleService.popupRadius : (height / 2))

    color: isExpanded
        ? Colors.surface
        : (isRecording
            ? (recordingWidget.hovered ? Colors.dangerSurfaceHover : Colors.dangerSurface)
            : (isShowingNotif
                ? Colors.surfaceElevated
                : (clockWidget.hovered ? Colors.surfaceElevated : (BarStyleService.isBarUnified ? "transparent" : Colors.surface))))

    border.color: isExpanded
        ? Colors.borderPanel
        : (isRecording
            ? Colors.danger
            : (isShowingNotif
                ? Colors.primary
                : (clockWidget.hovered ? Colors.borderHover : (BarStyleService.isBarUnified ? "transparent" : Colors.border))))
    border.width: (BarStyleService.isBarUnified && !isExpanded && !isRecording && !isShowingNotif && !clockWidget.hovered) ? 0 : 1

    clip: true
    z: isExpanded ? 10 : 2

    Behavior on width {
        NumberAnimation {
            duration: centerPill.isExpanded
                ? AnimationService.expandWidthDuration
                : (centerPill.isShowingNotif
                    ? AnimationService.notifEnterDuration
                    : (centerPill.isRecording ? AnimationService.expandDuration : AnimationService.collapseDuration))
            easing.type: (centerPill.isExpanded || centerPill.isShowingNotif || centerPill.isRecording)
                ? AnimationService.expandEasing
                : AnimationService.collapseEasing
            easing.overshoot: (centerPill.isExpanded || centerPill.isShowingNotif) ? AnimationService.overshoot : 1.0
        }
    }
    Behavior on height {
        NumberAnimation {
            duration: centerPill.isExpanded
                ? AnimationService.expandHeightDuration
                : (centerPill.isShowingNotif
                    ? AnimationService.notifEnterDuration
                    : (centerPill.isRecording ? AnimationService.expandDuration : AnimationService.collapseDuration))
            easing.type: (centerPill.isExpanded || centerPill.isShowingNotif || centerPill.isRecording)
                ? AnimationService.expandEasing
                : AnimationService.collapseEasing
            easing.overshoot: (centerPill.isExpanded || centerPill.isShowingNotif) ? AnimationService.overshoot : 1.0
        }
    }
    Behavior on radius {
        NumberAnimation {
            duration: centerPill.isExpanded ? AnimationService.expandDuration : AnimationService.collapseDuration
            easing.type: AnimationService.expandEasing
        }
    }
    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }

    DotMatrixBackground {
        spacing: 24
        dotOpacity: 0.025
        visible: opacity > 0.01
        opacity: centerPill.isExpanded ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    AuroraMistBackground {
        opacity: centerPill.isExpanded ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 220 } }
    }

    CadCornerMarks {
        markSize: 8
        markColor: Colors.cadMark
        opacity: (centerPill.isExpanded && Colors.isAurora) ? 0.75 : 0.0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // 1. IDLE STATE: Clock & Date
    ClockWidget {
        id: clockWidget
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        barWindow: centerPill.barWindow
        active: !centerPill.isExpanded && !centerPill.isShowingNotif && !centerPill.isRecording
    }

    // 2. RECORDING STATE: Dynamic Island Screen Recorder
    RecordingWidget {
        id: recordingWidget
        active: centerPill.isRecording
    }

    // 3. INCOMING NOTIFICATION STATE: Dynamic Island Banner
    NotificationBannerWidget {
        id: notifBanner
        active: centerPill.isShowingNotif && !centerPill.isRecording
    }

    // 4. EXPANDED STATE: Interactive Modules
    ExpandedModuleHost {
        id: moduleContent
        barWindow: centerPill.barWindow
        activeModule: centerPill.activeModule
        isExpanded: centerPill.isExpanded
    }
}

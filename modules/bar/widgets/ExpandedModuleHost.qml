import QtQuick
import "../../../services"
import "../../launcher"
import "../../clipboard"
import "../../wallpaper"
import "../../power"
import "../../calendar"
import "../../notifications"
import "../../control"

Item {
    id: moduleContent

    property var barWindow: null
    property string activeModule: ""
    property bool isExpanded: false

    anchors.fill: parent
    anchors.topMargin: isExpanded ? 0 : AnimationService.contentOffsetY
    clip: true
    visible: opacity > 0.01
    opacity: isExpanded ? 1.0 : 0.0

    Behavior on opacity {
        NumberAnimation {
            duration: moduleContent.isExpanded ? AnimationService.contentFadeInDuration : AnimationService.contentFadeOutDuration
            easing.type: moduleContent.isExpanded ? Easing.OutCubic : Easing.InQuad
        }
    }
    Behavior on anchors.topMargin {
        NumberAnimation {
            duration: moduleContent.isExpanded ? AnimationService.expandDuration : AnimationService.collapseDuration
            easing.type: moduleContent.isExpanded ? AnimationService.expandEasing : AnimationService.collapseEasing
        }
    }

    function closeHost() {
        if (barWindow) barWindow.activeModule = "";
    }

    function handleLauncherEscape() {
        return appLauncher.handleEscape();
    }

    AppLauncher {
        id: appLauncher
        anchors.fill: parent
        anchors.margins: 10
        visible: moduleContent.activeModule === "launcher"
        onCloseRequested: moduleContent.closeHost()
    }

    Clipboard {
        anchors.fill: parent
        anchors.margins: 10
        visible: moduleContent.activeModule === "clipboard"
        onCloseRequested: moduleContent.closeHost()
    }

    WallpaperPicker {
        anchors.fill: parent
        anchors.margins: 10
        visible: moduleContent.activeModule === "wallpaper"
        onCloseRequested: moduleContent.closeHost()
    }

    PowerMenu {
        anchors.fill: parent
        anchors.margins: 10
        visible: moduleContent.activeModule === "power"
        onCloseRequested: moduleContent.closeHost()
    }

    CalendarView {
        anchors.fill: parent
        anchors.margins: 12
        visible: moduleContent.activeModule === "calendar"
        onCloseRequested: moduleContent.closeHost()
    }

    NotificationCenter {
        anchors.fill: parent
        anchors.margins: 12
        visible: moduleContent.activeModule === "notifications"
        onCloseRequested: moduleContent.closeHost()
    }

    ControlCenter {
        anchors.fill: parent
        anchors.topMargin: 12
        anchors.bottomMargin: 12
        anchors.leftMargin: 14
        anchors.rightMargin: 10
        visible: moduleContent.activeModule === "control"
        onCloseRequested: moduleContent.closeHost()
    }
}

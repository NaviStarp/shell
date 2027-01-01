import QtQuick
import QtQuick.Layouts
import "../../../theme"
import "../../../services"

Item {
    id: clockContainer

    property var barWindow: null
    property bool active: true
    readonly property bool hovered: clockMouse.containsMouse
    readonly property int contentWidth: clockRow.implicitWidth + 24

    property var currentTime: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: clockContainer.currentTime = new Date()
    }

    width: contentWidth
    height: 32
    visible: opacity > 0.01
    opacity: active ? 1.0 : 0.0
    scale: clockMouse.pressed ? 0.96 : 1.0

    Behavior on opacity {
        NumberAnimation {
            duration: !clockContainer.active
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
        enabled: clockContainer.active
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (!clockContainer.barWindow) return;
            if (mouse.button === Qt.LeftButton) {
                clockContainer.barWindow.toggleModule("calendar");
            } else if (mouse.button === Qt.RightButton) {
                clockContainer.barWindow.toggleModule("power");
            } else if (mouse.button === Qt.MiddleButton) {
                clockContainer.barWindow.toggleModule("control");
            }
        }
    }

    RowLayout {
        id: clockRow
        anchors.centerIn: parent
        spacing: 8

        Text {
            id: dateDisplay
            text: Qt.formatDateTime(clockContainer.currentTime, "ddd d MMM")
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
            text: Qt.formatDateTime(clockContainer.currentTime, "hh:mm")
            color: Colors.text
            font.family: Colors.fontMono
            font.pixelSize: 12
            font.bold: true
            Layout.alignment: Qt.AlignVCenter
        }
    }
}

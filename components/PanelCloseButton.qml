import QtQuick
import "../theme"

Rectangle {
    id: root

    property int size: 24
    property bool circular: false
    property bool dangerHover: true

    signal clicked()

    width: size
    height: size
    radius: circular ? (size / 2) : Colors.radiusSm
    color: closeMouse.containsMouse ? (circular ? Colors.surfaceElevated : Colors.hover) : "transparent"
    border.color: closeMouse.containsMouse ? Colors.borderHover : "transparent"
    border.width: 1

    scale: closeMouse.pressed ? 0.90 : (closeMouse.containsMouse ? 1.08 : 1.0)
    Behavior on scale {
        NumberAnimation {
            duration: closeMouse.pressed ? 60 : 140
            easing.type: Easing.OutBack
            easing.overshoot: 1.15
        }
    }
    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 120 } }

    Text {
        anchors.centerIn: parent
        text: "󰅖"
        color: closeMouse.containsMouse ? (root.dangerHover ? Colors.danger : Colors.text) : Colors.textMuted
        font.family: Colors.fontMono
        font.pixelSize: root.size >= 26 ? 12 : 11
        font.bold: true
    }

    MouseArea {
        id: closeMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

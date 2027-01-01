import QtQuick
import "../theme"

Item {
    id: root

    property bool showAuth: false
    property bool entered: false
    property var currentTime: new Date()

    signal unlockRequested()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    implicitWidth: clockColumn.implicitWidth
    implicitHeight: clockColumn.implicitHeight
    width: implicitWidth
    height: implicitHeight

    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    anchors.verticalCenterOffset: root.showAuth ? -150 : 0

    Behavior on anchors.verticalCenterOffset {
        NumberAnimation {
            duration: 520
            easing.type: Easing.OutBack
            easing.overshoot: 1.10
        }
    }

    Column {
        id: clockColumn
        anchors.centerIn: parent
        spacing: 4

        scale: root.showAuth ? 0.88 : (root.entered ? 1.0 : 0.92)
        opacity: root.entered ? 1.0 : 0.0

        Behavior on scale {
            NumberAnimation {
                duration: 480
                easing.type: Easing.OutCubic
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 420
                easing.type: Easing.OutCubic
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(root.currentTime, "hh:mm")
            font.family: Colors.fontSans
            font.pixelSize: 84
            font.bold: true
            color: Colors.text
            font.letterSpacing: -1.0
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: {
                var d = Qt.formatDateTime(root.currentTime, "dddd, d 'de' MMMM");
                return d.charAt(0).toUpperCase() + d.slice(1);
            }
            font.family: Colors.fontSans
            font.pixelSize: 16
            font.weight: Font.Medium
            color: Colors.textMuted
            font.letterSpacing: 0.3
        }
    }

    // Pista ambiental minimalista (visible únicamente en modo reposo)
    Rectangle {
        id: ambientHint
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: clockColumn.bottom
        anchors.topMargin: 32
        height: 32
        width: hintRow.implicitWidth + 28
        radius: height / 2
        color: Colors.surfacePill
        border.color: Colors.isAurora ? Colors.borderPanel : Colors.borderEmerald
        border.width: 1

        opacity: (!root.showAuth && root.entered) ? 0.85 : 0.0
        scale: (!root.showAuth && root.entered) ? 1.0 : 0.90
        visible: opacity > 0.01

        Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 360; easing.type: Easing.OutBack } }

        // Row {
        //     id: hintRow
        //     anchors.centerIn: parent
        //     spacing: 8
        //
        //     Text {
        //         text: "󰌾"
        //         color: Colors.primary
        //         font.family: Colors.fontMono
        //         font.pixelSize: 12
        //         anchors.verticalCenter: parent.verticalCenter
        //     }
        //
        //     Text {
        //         text: "Toca o pulsa cualquier tecla para desbloquear"
        //         color: Colors.textMuted
        //         font.family: Colors.fontSans
        //         font.pixelSize: 11
        //         font.weight: Font.Medium
        //         anchors.verticalCenter: parent.verticalCenter
        //     }
        // }

        SequentialAnimation on opacity {
            running: !root.showAuth && root.entered && !Colors.isAurora
            loops: Animation.Infinite
            NumberAnimation { to: 0.45; duration: 1600; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.90; duration: 1600; easing.type: Easing.InOutSine }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unlockRequested()
        }
    }
}

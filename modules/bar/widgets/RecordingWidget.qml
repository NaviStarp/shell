import QtQuick
import QtQuick.Layouts
import "../../../theme"
import "../../../services"

Item {
    id: recContainer

    property bool active: false
    readonly property bool hovered: recMouse.containsMouse

    function formatRecordingTime(secs) {
        var m = Math.floor(secs / 60);
        var s = secs % 60;
        var mm = m < 10 ? "0" + m : m.toString();
        var ss = s < 10 ? "0" + s : s.toString();
        return mm + ":" + ss;
    }

    anchors.fill: parent
    visible: opacity > 0.01
    opacity: active ? 1.0 : 0.0
    scale: active ? (recMouse.pressed ? 0.96 : (recMouse.containsMouse ? 1.02 : 1.0)) : 0.96

    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    MouseArea {
        id: recMouse
        anchors.fill: parent
        enabled: recContainer.active
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: RecordingService.stopRecording()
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
                    running: recContainer.active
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
                    running: recContainer.active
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
            text: recContainer.formatRecordingTime(RecordingService.elapsedSeconds)
            color: Colors.text
            font.family: Colors.fontMono
            font.pixelSize: 11
            font.bold: true
            Layout.alignment: Qt.AlignVCenter
        }

        Rectangle {
            width: 1
            height: 10
            color: Colors.borderHighlight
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

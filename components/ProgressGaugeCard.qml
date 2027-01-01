import QtQuick
import QtQuick.Layouts
import "../theme"

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string valueText: ""
    property string subtitle: ""
    property real progress: 0
    property bool alert: false

    radius: Colors.isAurora ? Colors.radiusLg : 12
    color: Colors.isAurora ? Colors.surfaceCard : Colors.surfaceElevated
    border.color: root.alert ? Colors.danger : Colors.border
    border.width: 1

    Behavior on border.color { ColorAnimation { duration: 150 } }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 6

        RowLayout {
            Layout.fillWidth: true

            Row {
                spacing: 6

                Text {
                    text: root.icon
                    color: root.alert ? Colors.danger : Colors.primary
                    font.family: Colors.fontMono
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: root.title
                    color: Colors.text
                    font.family: Colors.fontSans
                    font.pixelSize: 11
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: root.valueText
                color: root.alert ? Colors.danger : Colors.text
                font.family: Colors.fontMono
                font.pixelSize: 11
                font.bold: true
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 8
            radius: 4
            color: Colors.isAurora ? Colors.surfacePill : Colors.surface
            border.color: Colors.border
            border.width: 1

            Rectangle {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: Math.max(0, Math.min(parent.width, parent.width * Math.max(0, Math.min(1, root.progress))))
                radius: 4
                color: root.alert ? Colors.danger : Colors.primary

                Behavior on width {
                    NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
                }
            }
        }

        Text {
            text: root.subtitle
            color: root.alert ? Colors.danger : Colors.textDim
            font.family: Colors.fontSans
            font.pixelSize: 9
            Layout.fillWidth: true
            elide: Text.ElideRight
        }
    }
}

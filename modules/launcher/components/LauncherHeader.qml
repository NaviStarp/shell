import QtQuick
import QtQuick.Layouts
import "../../../theme"
import "../../../components"

RowLayout {
    id: root

    property string currentMode: "apps"
    property string itemCountText: ""

    signal modeSelected(string mode)
    signal closeRequested()

    spacing: 8

    Rectangle {
        width: 22
        height: 22
        radius: 11
        color: Colors.primaryGlow
        border.color: Colors.borderEmerald
        border.width: 1

        Text {
            anchors.centerIn: parent
            text: ""
            color: Colors.primary
            font.family: Colors.fontMono
            font.pixelSize: 12
        }
    }

    Text {
        text: Colors.isAurora ? "Lanzador" : "LANZADOR"
        color: Colors.text
        font.family: Colors.fontSans
        font.pixelSize: 12
        font.bold: true
        font.letterSpacing: Colors.isAurora ? 0.0 : 0.5
    }

    Item { Layout.fillWidth: true }

    // Cápsula Segmentada de Modos (Estilo Apple)
    Rectangle {
        height: 26
        width: segRow.implicitWidth + 8
        radius: 13
        color: Colors.surfacePill
        border.color: Colors.border
        border.width: 1

        Row {
            id: segRow
            anchors.centerIn: parent
            spacing: 2

            component ModeTab: Rectangle {
                id: tabBtn
                property string modeId: "apps"
                property string iconChar: ""
                property string labelText: ""
                property string keyHint: ""
                property bool isActive: root.currentMode === modeId

                width: tabContent.implicitWidth + 14
                height: 20
                radius: 10
                color: isActive ? Colors.primaryGlow : (tabMouse.containsMouse ? Colors.hover : "transparent")
                border.color: isActive ? Colors.primary : "transparent"
                border.width: 1

                scale: tabMouse.pressed ? 0.92 : (tabMouse.containsMouse ? 1.04 : 1.0)
                Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutBack } }
                Behavior on color { ColorAnimation { duration: 100 } }
                Behavior on border.color { ColorAnimation { duration: 100 } }

                Row {
                    id: tabContent
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        text: tabBtn.iconChar
                        color: tabBtn.isActive ? Colors.primary : (tabMouse.containsMouse ? Colors.text : Colors.textDim)
                        font.family: Colors.fontMono
                        font.pixelSize: 10
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: tabBtn.labelText
                        color: tabBtn.isActive ? Colors.primary : (tabMouse.containsMouse ? Colors.text : Colors.textMuted)
                        font.family: Colors.fontSans
                        font.pixelSize: 9
                        font.bold: tabBtn.isActive
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        visible: tabBtn.keyHint !== ""
                        text: tabBtn.keyHint
                        color: tabBtn.isActive ? Colors.primary : Colors.textDim
                        opacity: tabBtn.isActive ? 0.85 : 0.65
                        font.family: Colors.fontMono
                        font.pixelSize: 7
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: tabMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.modeSelected(tabBtn.modeId)
                }
            }

            ModeTab {
                modeId: "apps"
                iconChar: "󰣆"
                labelText: "Apps"
                keyHint: "1"
            }

            ModeTab {
                modeId: "calc"
                iconChar: "󰃬"
                labelText: "Calculadora"
                keyHint: "2"
            }

            ModeTab {
                modeId: "emojis"
                iconChar: "󰞅"
                labelText: "Emojis"
                keyHint: "3"
            }
        }
    }

    Item { Layout.fillWidth: true }

    // Badge de Estado / Contador
    Rectangle {
        height: 20
        width: countText.implicitWidth + 12
        radius: Colors.radiusSm
        color: "transparent"
        border.color: "transparent"
        border.width: 1

        Text {
            id: countText
            anchors.centerIn: parent
            text: root.itemCountText
            color: Colors.primary
            font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
            font.pixelSize: 9
            font.weight: Font.DemiBold
            font.letterSpacing: Colors.isAurora ? 0.0 : 0.5
        }
    }

    PanelCloseButton {
        size: 24
        circular: true
        onClicked: root.closeRequested()
    }
}

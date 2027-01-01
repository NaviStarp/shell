import QtQuick
import QtQuick.Layouts
import Quickshell
import "../theme"

Item {
    id: root

    property bool showAuth: false
    property bool entered: false

    signal powerCommandRequested(string command)

    anchors.fill: parent
    z: 3

    // 1. CABECERA SUPERIOR
    Item {
        id: topHeader
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 28
        height: 32

        opacity: (root.showAuth && root.entered) ? 1.0 : 0.0
        y: (root.showAuth && root.entered) ? 0 : -25
        visible: opacity > 0.01

        Behavior on opacity { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.10 } }

        RowLayout {
            anchors.fill: parent

            Rectangle {
                height: 26
                width: secBadgeRow.implicitWidth + 16
                radius: height / 2
                color: Colors.surfacePill
                border.color: Colors.isAurora ? Colors.borderPanel : Colors.borderEmerald
                border.width: 1

                Row {
                    id: secBadgeRow
                    anchors.centerIn: parent
                    spacing: 6

                    Rectangle {
                        width: 5
                        height: 5
                        radius: 2.5
                        color: Colors.primary
                        anchors.verticalCenter: parent.verticalCenter

                        SequentialAnimation on opacity {
                            running: !Colors.isAurora
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.3; duration: 900; easing.type: Easing.InOutQuad }
                            NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutQuad }
                        }
                    }

                    Text {
                        text: Colors.isAurora ? "Sesión protegida · Sway" : "SWAY WAYLAND // SECURED SESSION"
                        color: Colors.isAurora ? Colors.text : Colors.primary
                        font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                        font.pixelSize: Colors.isAurora ? 10 : 9
                        font.bold: true
                        font.letterSpacing: Colors.isAurora ? 0.0 : 0.8
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                height: 26
                width: hostBadgeRow.implicitWidth + 16
                radius: height / 2
                color: Colors.surfacePill
                border.color: Colors.border
                border.width: 1

                Row {
                    id: hostBadgeRow
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        text: "󰌾"
                        color: Colors.textMuted
                        font.family: Colors.fontMono
                        font.pixelSize: 11
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: (Quickshell.env("USER") || "user") + "@" + (Quickshell.env("HOSTNAME") || "sway")
                        color: Colors.textMuted
                        font.family: Colors.fontMono
                        font.pixelSize: 10
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
    }

    // 2. PIE INFERIOR (ACCIONES Y ATAJOS)
    Item {
        id: bottomFooter
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 28
        height: 36

        opacity: (root.showAuth && root.entered) ? 1.0 : 0.0
        y: (root.showAuth && root.entered) ? 0 : 25
        visible: opacity > 0.01

        Behavior on opacity { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 1.10 } }

        RowLayout {
            anchors.fill: parent

            Rectangle {
                height: 28
                width: suspRow.implicitWidth + 16
                radius: height / 2
                color: suspMouse.containsMouse ? Colors.hover : Colors.surfacePill
                border.color: suspMouse.containsMouse ? Colors.borderHover : Colors.border
                border.width: 1
                scale: suspMouse.pressed ? 0.90 : 1.0

                Behavior on scale { NumberAnimation { duration: 80; easing.type: Easing.OutBack } }

                Row {
                    id: suspRow
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        text: "󰤄"
                        color: Colors.primary
                        font.family: Colors.fontMono
                        font.pixelSize: 11
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: Colors.isAurora ? "Suspender" : "SUSPENDER"
                        color: Colors.textMuted
                        font.family: Colors.fontSans
                        font.pixelSize: 9
                        font.bold: true
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: suspMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.powerCommandRequested("systemctl suspend")
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: Colors.isAurora ? "Esc Volver  ·  Enter Desbloquear" : "[ ESC ] VOLVER  ·  [ ENTER ] DESBLOQUEAR"
                color: Colors.textDim
                font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                font.pixelSize: Colors.isAurora ? 10 : 9
                font.letterSpacing: Colors.isAurora ? 0.0 : 0.6
                opacity: 0.65
            }

            Item { Layout.fillWidth: true }

            RowLayout {
                spacing: 8

                Rectangle {
                    height: 28
                    width: rebootRow.implicitWidth + 16
                    radius: height / 2
                    color: rebMouse.containsMouse ? Colors.warningSurface : Colors.surfacePill
                    border.color: rebMouse.containsMouse ? Colors.warning : Colors.border
                    border.width: 1
                    scale: rebMouse.pressed ? 0.90 : 1.0

                    Behavior on scale { NumberAnimation { duration: 80; easing.type: Easing.OutBack } }

                    Row {
                        id: rebootRow
                        anchors.centerIn: parent
                        spacing: 5

                        Text {
                            text: "󰜉"
                            color: Colors.warning
                            font.family: Colors.fontMono
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: Colors.isAurora ? "Reiniciar" : "REINICIAR"
                            color: Colors.textMuted
                            font.family: Colors.fontSans
                            font.pixelSize: 9
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: rebMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.powerCommandRequested("systemctl reboot")
                    }
                }

                Rectangle {
                    height: 28
                    width: powerRow.implicitWidth + 16
                    radius: height / 2
                    color: pwrMouse.containsMouse ? Colors.dangerSurface : Colors.surfacePill
                    border.color: pwrMouse.containsMouse ? Colors.error : Colors.border
                    border.width: 1
                    scale: pwrMouse.pressed ? 0.90 : 1.0

                    Behavior on scale { NumberAnimation { duration: 80; easing.type: Easing.OutBack } }

                    Row {
                        id: powerRow
                        anchors.centerIn: parent
                        spacing: 5

                        Text {
                            text: "󰐥"
                            color: Colors.error
                            font.family: Colors.fontMono
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: Colors.isAurora ? "Apagar" : "APAGAR"
                            color: Colors.textMuted
                            font.family: Colors.fontSans
                            font.pixelSize: 9
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: pwrMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.powerCommandRequested("systemctl poweroff")
                    }
                }
            }
        }
    }
}

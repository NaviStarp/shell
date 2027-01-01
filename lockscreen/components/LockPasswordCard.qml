import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../theme"
import "../shared"

Rectangle {
    id: lockCard

    property bool showAuth: false
    property bool entered: false
    property bool isAuthenticating: false
    property bool authError: false
    property bool authSuccess: false
    property bool inputFocused: false
    property string password: ""
    property bool capsLockOn: false

    property real xOffset: 0

    signal focusInputRequested()
    signal submitRequested()

    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
    anchors.horizontalCenterOffset: lockCard.xOffset

    width: 370
    implicitHeight: cardContent.implicitHeight + 44
    radius: 14
    color: Colors.surface
    border.color: lockCard.authError
        ? Colors.error
        : (lockCard.authSuccess ? Colors.primary : (lockCard.isAuthenticating ? Colors.borderEmeraldGlow : Colors.borderPanel))
    border.width: 1
    clip: true

    opacity: (lockCard.showAuth && lockCard.entered) ? 1.0 : 0.0
    scale: lockCard.authSuccess ? 1.04 : ((lockCard.showAuth && lockCard.entered) ? 1.0 : 0.88)
    visible: opacity > 0.001

    Behavior on anchors.topMargin { NumberAnimation { duration: 500; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
    Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: lockCard.authSuccess ? 200 : 500; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }

    // Animación de Agitado (Apple Shake) en caso de contraseña errónea
    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: lockCard; property: "xOffset"; to: -14; duration: 45; easing.type: Easing.OutQuad }
        NumberAnimation { target: lockCard; property: "xOffset"; to: 14; duration: 50; easing.type: Easing.InOutQuad }
        NumberAnimation { target: lockCard; property: "xOffset"; to: -10; duration: 50; easing.type: Easing.InOutQuad }
        NumberAnimation { target: lockCard; property: "xOffset"; to: 10; duration: 50; easing.type: Easing.InOutQuad }
        NumberAnimation { target: lockCard; property: "xOffset"; to: -5; duration: 45; easing.type: Easing.InOutQuad }
        NumberAnimation { target: lockCard; property: "xOffset"; to: 5; duration: 45; easing.type: Easing.InOutQuad }
        NumberAnimation { target: lockCard; property: "xOffset"; to: 0; duration: 40; easing.type: Easing.OutQuad }
    }

    onAuthErrorChanged: {
        if (authError) shakeAnim.restart();
    }

    CadCornerMarks {
        markSize: 6
        markColor: lockCard.authError ? Colors.error : (Colors.isAurora ? Colors.cadMark : Colors.primary)
        opacity: Colors.isAurora ? 0.8 : 0.45
    }

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Colors.specularLine
    }

    ColumnLayout {
        id: cardContent
        anchors.top: parent.top
        anchors.topMargin: 22
        anchors.left: parent.left
        anchors.leftMargin: 22
        anchors.right: parent.right
        anchors.rightMargin: 22
        spacing: 18

        // Perfil de Usuario con Avatar Circular
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            Item {
                width: 72
                height: 72
                Layout.alignment: Qt.AlignHCenter

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: Colors.surfacePill
                    border.color: lockCard.authError ? Colors.error : (lockCard.authSuccess ? Colors.primary : Colors.borderEmerald)
                    border.width: 1

                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }

                ClippingRectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: width / 2
                    color: Colors.surfaceElevated

                    Image {
                        id: avatarImg
                        anchors.fill: parent
                        source: "file://" + Quickshell.env("HOME") + "/.face"
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 128
                        sourceSize.height: 128
                        visible: status === Image.Ready
                        asynchronous: true
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !avatarImg.visible
                        text: "󰀉"
                        font.family: Colors.fontMono
                        font.pixelSize: 30
                        color: lockCard.authError ? Colors.error : Colors.primary
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 9
                    height: 9
                    radius: 4.5
                    color: lockCard.authError ? Colors.error : (lockCard.authSuccess ? Colors.primary : (lockCard.isAuthenticating ? Colors.info : Colors.primary))
                    border.color: Colors.surface
                    border.width: 1.5
                    z: 3

                    Rectangle {
                        anchors.centerIn: parent
                        width: 13
                        height: 13
                        radius: 6.5
                        color: parent.color
                        opacity: 0.25
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: (Quickshell.env("USER") || "USER").toUpperCase()
                font.family: Colors.fontSans
                font.pixelSize: 14
                font.bold: true
                font.letterSpacing: 0.8
                color: Colors.text
            }
        }

        // Campo de Entrada de Contraseña (Cápsula Apple Obsidian)
        Rectangle {
            id: passBox
            Layout.fillWidth: true
            height: 44
            radius: height / 2
            color: Colors.surfacePill
            border.color: lockCard.authError
                ? Colors.error
                : (lockCard.authSuccess
                    ? Colors.primary
                    : (lockCard.isAuthenticating
                        ? Colors.info
                        : (lockCard.inputFocused ? Colors.primary : Colors.border)))
            border.width: 1

            Behavior on border.color { ColorAnimation { duration: 120 } }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onClicked: lockCard.focusInputRequested()
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 6
                spacing: 10

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: lockCard.authSuccess ? "󰌿" : (lockCard.authError ? "󰅖" : (lockCard.isAuthenticating ? "󱑊" : "󰌾"))
                    color: lockCard.authError ? Colors.error : (lockCard.authSuccess ? Colors.primary : (lockCard.isAuthenticating ? Colors.info : Colors.primary))
                    font.family: Colors.fontMono
                    font.pixelSize: 15

                    Behavior on color { ColorAnimation { duration: 120 } }
                }

                Item {
                    Layout.fillWidth: true
                    height: parent.height
                    clip: true

                    Row {
                        anchors.centerIn: parent
                        spacing: 2
                        visible: lockCard.password.length === 0

                        Text {
                            text: "Escriba la contraseña..."
                            color: Colors.textDim
                            font.family: Colors.fontSans
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "|"
                            color: Colors.primary
                            font.family: Colors.fontMono
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter

                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.1; duration: 500 }
                                NumberAnimation { to: 1.0; duration: 500 }
                            }
                        }
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        visible: lockCard.password.length > 0

                        Repeater {
                            model: Math.min(lockCard.password.length, 20)

                            Rectangle {
                                width: 7
                                height: 7
                                radius: 3.5
                                color: lockCard.authError ? Colors.error : (lockCard.authSuccess ? Colors.primary : Colors.secondary)
                                border.color: lockCard.authError ? Colors.danger : Colors.primary
                                border.width: 1

                                scale: 0.0
                                Component.onCompleted: scale = 1.0

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: 160
                                        easing.type: Easing.OutBack
                                        easing.overshoot: 1.25
                                    }
                                }
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }
                        }
                    }
                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    Layout.alignment: Qt.AlignVCenter
                    color: enterBtnMouse.containsMouse ? Colors.hover : "transparent"
                    border.color: enterBtnMouse.containsMouse ? Colors.borderHover : "transparent"
                    border.width: 1
                    scale: enterBtnMouse.pressed ? 0.88 : (enterBtnMouse.containsMouse ? 1.06 : 1.0)

                    Behavior on scale {
                        NumberAnimation {
                            duration: enterBtnMouse.pressed ? 60 : 140
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.15
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "󰁔"
                        color: lockCard.password.length > 0 ? Colors.primary : Colors.textDim
                        font.family: Colors.fontMono
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: enterBtnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: lockCard.submitRequested()
                    }
                }
            }
        }

        // Badge de Bloqueo de Mayúsculas
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            height: lockCard.capsLockOn ? 22 : 0
            width: capsRow.implicitWidth + 14
            radius: Colors.radiusSm
            color: Colors.warningSurface
            border.color: Colors.warning
            border.width: 1
            visible: height > 0
            clip: true

            Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

            Row {
                id: capsRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰪛"
                    color: Colors.warning
                    font.family: Colors.fontMono
                    font.pixelSize: 10
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: Colors.isAurora ? "Bloq Mayús activado" : "BLOQ MAYÚS ACTIVADO"
                    color: Colors.warning
                    font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
                    font.pixelSize: Colors.isAurora ? 9 : 8
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        // Etiqueta de Estado / Mensaje de Retroalimentación
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: {
                if (Colors.isAurora) {
                    if (lockCard.authSuccess) return "Acceso autorizado";
                    if (lockCard.authError) return "Contraseña incorrecta";
                    if (lockCard.isAuthenticating) return "Verificando...";
                    return "Pulsa Enter para desbloquear";
                }
                if (lockCard.authSuccess) return "[ ACCESO AUTORIZADO · DESBLOQUEANDO ]";
                if (lockCard.authError) return "[ CONTRASEÑA INCORRECTA ]";
                if (lockCard.isAuthenticating) return "[ VERIFICANDO CREDENCIALES... ]";
                return "[ PRESIONE ENTER PARA DESBLOQUEAR ]";
            }
            font.family: Colors.isAurora ? Colors.fontSans : Colors.fontMono
            font.pixelSize: Colors.isAurora ? 10 : 9
            font.bold: lockCard.authError || lockCard.authSuccess
            font.letterSpacing: Colors.isAurora ? 0.0 : 0.6
            color: lockCard.authError ? Colors.error : (lockCard.authSuccess ? Colors.primary : (lockCard.isAuthenticating ? Colors.info : Colors.textDim))

            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
}

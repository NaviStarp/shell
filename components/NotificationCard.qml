import QtQuick
import QtQuick.Layouts
import Quickshell
import "../theme"

Rectangle {
    id: card

    property var notification: null
    property int itemIndex: -1

    signal activated(var notification)
    signal dismissed(int index, int notificationId)
    signal actionInvoked(int notificationId, string identifier)
    signal imageClicked(var notification)

    implicitHeight: cardCol.implicitHeight + 16
    radius: Colors.radiusSm
    color: itemMouse.containsMouse ? Colors.surfaceElevated : (Colors.isAurora ? Colors.surfaceCard : Colors.surfacePill)
    border.color: itemMouse.containsMouse ? Colors.borderHover : Colors.border
    border.width: 1
    clip: true

    scale: itemMouse.pressed ? 0.985 : (itemMouse.containsMouse ? 1.008 : 1.0)
    Behavior on scale {
        NumberAnimation {
            duration: itemMouse.pressed ? 60 : 140
            easing.type: Easing.OutBack
            easing.overshoot: 1.10
        }
    }
    Behavior on color { ColorAnimation { duration: 100 } }
    Behavior on border.color { ColorAnimation { duration: 100 } }

    readonly property string resolvedIcon: {
        if (!card.notification) return "";
        var iconName = card.notification.appIcon || "";
        if (iconName !== "") {
            var p = Quickshell.iconPath(iconName, true);
            if (p && p !== "") return p;
        }
        var app = (card.notification.appName || "").toLowerCase().trim();
        if (app === "discord" || app === "vesktop") {
            var d = Quickshell.iconPath("discord", true) || Quickshell.iconPath("vesktop", true);
            if (d) return d;
        }
        var p2 = Quickshell.iconPath(app, true);
        if (p2 && p2 !== "") return p2;
        return "";
    }

    AuroraSweepOverlay {
        id: cardSweep
    }

    MouseArea {
        id: itemMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor

        onEntered: cardSweep.trigger(mouseX, mouseY)

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton || mouse.button === Qt.MiddleButton) {
                card.dismissed(card.itemIndex, card.notification ? card.notification.id : -1);
            } else {
                card.activated(card.notification);
            }
        }
    }

    ColumnLayout {
        id: cardCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 10
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                width: 20
                height: 20
                radius: 4
                color: Colors.mediaBg
                border.color: Colors.border
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                Image {
                    anchors.fill: parent
                    anchors.margins: 2
                    source: card.resolvedIcon
                    visible: card.resolvedIcon !== ""
                    fillMode: Image.PreserveAspectFit
                }

                Text {
                    anchors.centerIn: parent
                    text: "󰂚"
                    visible: card.resolvedIcon === ""
                    color: Colors.primary
                    font.family: Colors.fontMono
                    font.pixelSize: 11
                }
            }

            Text {
                text: card.notification ? (card.notification.appName || "Sistema") : ""
                color: itemMouse.containsMouse ? Colors.primary : Colors.text
                font.family: Colors.fontSans
                font.pixelSize: 11
                font.bold: true
                elide: Text.ElideRight
                textFormat: Text.PlainText
                Layout.alignment: Qt.AlignVCenter

                Behavior on color { ColorAnimation { duration: 100 } }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "󰅖 Clic derecho: borrar"
                color: Colors.textDim
                font.family: Colors.fontSans
                font.pixelSize: 9
                visible: itemMouse.containsMouse
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: card.notification ? (card.notification.time || "") : ""
                color: Colors.textDim
                font.family: Colors.fontMono
                font.pixelSize: 10
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                width: 18
                height: 18
                radius: Colors.radiusSm
                color: dismissMouse.containsMouse ? Colors.dangerSurface : "transparent"
                border.color: dismissMouse.containsMouse ? Colors.danger : "transparent"
                border.width: 1
                Layout.alignment: Qt.AlignVCenter
                z: 3

                Text {
                    anchors.centerIn: parent
                    text: "󰅖"
                    color: dismissMouse.containsMouse ? Colors.danger : Colors.textMuted
                    font.family: Colors.fontMono
                    font.pixelSize: 10
                }

                MouseArea {
                    id: dismissMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.dismissed(card.itemIndex, card.notification ? card.notification.id : -1)
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: text !== ""
            text: card.notification ? (card.notification.summary || "") : ""
            color: Colors.text
            font.family: Colors.fontSans
            font.pixelSize: 12
            font.bold: true
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
        }

        Text {
            Layout.fillWidth: true
            visible: text !== ""
            text: card.notification ? (card.notification.body || "") : ""
            color: Colors.textMuted
            font.family: Colors.fontSans
            font.pixelSize: 11
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
        }

        Rectangle {
            id: imgBox
            Layout.fillWidth: true
            Layout.preferredHeight: (visible && notifImg.status === Image.Ready) ? Math.min(140, Math.max(60, notifImg.paintedHeight + 8)) : 0
            radius: Colors.radiusSm
            color: Colors.mediaBg
            border.color: Colors.border
            border.width: 1
            clip: true
            visible: card.notification && card.notification.image && card.notification.image !== "" && notifImg.status === Image.Ready

            Image {
                id: notifImg
                anchors.fill: parent
                anchors.margins: 4
                source: {
                    if (!card.notification || !card.notification.image) return "";
                    var img = card.notification.image;
                    if (img.startsWith("image://") || img.startsWith("file://")) return img;
                    return "file://" + img;
                }
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: true
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.imageClicked(card.notification)
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: 6
            visible: card.notification && card.notification.actions && card.notification.actions.length > 0

            Repeater {
                model: (card.notification && card.notification.actions) ? card.notification.actions : []

                Rectangle {
                    id: actionBtn
                    required property var modelData
                    height: 22
                    width: actionTxt.implicitWidth + 14
                    radius: Colors.radiusSm
                    color: actionMouse.containsMouse ? Colors.primary : Colors.surfaceElevated
                    border.color: actionMouse.containsMouse ? Colors.primary : Colors.borderEmerald
                    border.width: 1

                    Text {
                        id: actionTxt
                        anchors.centerIn: parent
                        text: actionBtn.modelData ? (actionBtn.modelData.text || "Ejecutar") : ""
                        color: actionMouse.containsMouse ? Colors.onPrimary : Colors.primary
                        font.family: Colors.fontSans
                        font.pixelSize: 10
                        font.bold: true
                        textFormat: Text.PlainText
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (card.notification && actionBtn.modelData) {
                                card.actionInvoked(card.notification.id, actionBtn.modelData.identifier);
                            } else {
                                card.dismissed(card.itemIndex, card.notification ? card.notification.id : -1);
                            }
                        }
                    }
                }
            }
        }
    }
}

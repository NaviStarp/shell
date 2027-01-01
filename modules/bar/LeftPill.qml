import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import "../../theme"
import "../../components"
import "../../services"

Rectangle {
    id: leftPill

    property var barWindow: null
    property string screenName: barWindow ? (barWindow.screen ? barWindow.screen.name : "") : ""

    readonly property string activeWs: {
        if (SwayService.activeWorkspaceByOutput && SwayService.activeWorkspaceByOutput[screenName]) {
            return SwayService.activeWorkspaceByOutput[screenName];
        }
        return SwayService.activeWorkspaceName;
    }

    property real targetX: 12
    property real targetY: 8

    x: targetX
    y: targetY

    Behavior on x {
        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }
    Behavior on y {
        NumberAnimation {
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    height: 32
    width: leftRow.implicitWidth + 14
    radius: height / 2
    color: BarStyleService.isBarUnified ? "transparent" : Colors.surface
    border.color: BarStyleService.isBarUnified
        ? "transparent"
        : ((barWindow && (barWindow.activeModule === "launcher" || barWindow.activeModule === "control")) ? Colors.borderEmeraldGlow : Colors.border)
    border.width: BarStyleService.isBarUnified ? 0 : 1
    clip: true
    z: 2

    Behavior on color { ColorAnimation { duration: 180 } }
    Behavior on border.color { ColorAnimation { duration: 180 } }

    RowLayout {
        id: leftRow
        anchors.centerIn: parent
        spacing: 4

        // Launcher Button (NixOS Logo) — Izq: Launcher | Der: Panel de Control
        BarIconButton {
            icon: ""
            width: 26
            height: 24
            radius: height / 2
            Layout.alignment: Qt.AlignVCenter
            isActive: barWindow && (barWindow.activeModule === "launcher" || barWindow.activeModule === "control")
            activeColor: Colors.primary

            // Clic izquierdo
            onClicked: if (barWindow) barWindow.toggleModule("launcher")

            // Clic derecho
            // onRightClicked: if (barWindow) barWindow.toggleModule("control")
        }

        // Divider
        Rectangle {
            width: 1
            height: 12
            color: Colors.border
            Layout.alignment: Qt.AlignVCenter
        }

        // Workspace track container with sliding bottom bar indicator
        Item {
            id: wsTrack
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: wsRow.implicitWidth
            implicitHeight: 24

            readonly property var activeItem: {
                var actName = leftPill.activeWs;
                for (var i = 0; i < wsRepeater.count; i++) {
                    var it = wsRepeater.itemAt(i);
                    if (it && it.wsName === actName) {
                        return it;
                    }
                }
                return null;
            }

            // ----------------------------------------------------
            // ACTIVE HORIZONTAL BAR INDICATOR
            // ----------------------------------------------------
            Item {
                id: activeSlider
                z: 3
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -3
                height: 10

                readonly property real glowPadX: 6
                readonly property real barWidth: wsTrack.activeItem
                    ? Math.max(14, wsTrack.activeItem.width - 8)
                    : 14
                readonly property real targetWidth: barWidth + glowPadX * 2

                visible: opacity > 0.01
                opacity: wsTrack.activeItem !== null ? 1.0 : 0.0
                scale: (wsTrack.activeItem && wsTrack.activeItem.isPressed) ? 0.88 : 1.0

                x: wsTrack.activeItem
                    ? (wsTrack.activeItem.x + (wsTrack.activeItem.width - targetWidth) / 2)
                    : 0
                width: targetWidth

                layer.enabled: !Colors.isLight
                layer.smooth: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Colors.primary
                    shadowBlur: 0.6
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                    shadowOpacity: 0.75
                }

                Behavior on x {
                    NumberAnimation {
                        duration: 240
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.15
                    }
                }

                Behavior on width {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.12
                    }
                }

                Behavior on opacity {
                    NumberAnimation { duration: 150 }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 80
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.15
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.max(0, parent.width - activeSlider.glowPadX * 2)
                    height: 2
                    radius: 1
                    color: Colors.primary
                }
            }

            // Workspace buttons row
            Row {
                id: wsRow
                spacing: 4
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    id: wsRepeater
                    model: {
                        var list = SwayService.workspaces;
                        var sName = leftPill.screenName;
                        var filtered = [];
                        for (var i = 0; i < list.length; i++) {
                            if (sName === "" || list[i].output === sName) {
                                filtered.push(list[i]);
                            }
                        }
                        return filtered;
                    }

                    Item {
                        id: wsBtn
                        required property var modelData
                        readonly property string wsName: modelData ? (modelData.name || "") : ""
                        readonly property bool isCurrent: wsBtn.wsName === leftPill.activeWs
                        readonly property bool isPressed: wsMouse.pressed
                        readonly property bool isHovered: wsMouse.containsMouse

                        width: Math.max(24, numText.implicitWidth + 12)
                        height: 24
                        z: 2

                        Rectangle {
                            anchors.fill: parent
                            anchors.bottomMargin: 2
                            radius: Colors.radiusSm
                            color: wsBtn.isHovered && !wsBtn.isCurrent ? Colors.hover : "transparent"
                            scale: wsBtn.isPressed ? 0.90 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: wsBtn.isPressed ? 70 : 140
                                    easing.type: Easing.OutBack
                                    easing.overshoot: 1.15
                                }
                            }
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        Item {
                            id: numContainer
                            anchors.fill: parent

                            layer.enabled: wsBtn.isCurrent
                            layer.smooth: true
                            layer.effect: MultiEffect {
                                shadowEnabled: true
                                shadowColor: Colors.primary
                                shadowBlur: Colors.isLight ? 0.35 : 0.65
                                shadowHorizontalOffset: 0
                                shadowVerticalOffset: 0
                                shadowOpacity: Colors.isLight ? 0.35 : 0.90
                                shadowScale: 1.0
                            }

                            Text {
                                id: numText
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: -1.5
                                text: {
                                    var num = parseInt(wsBtn.wsName);
                                    if (!isNaN(num)) return num.toString();
                                    return wsBtn.wsName;
                                }
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                color: wsBtn.isCurrent ? Colors.primary : (wsBtn.isHovered ? Colors.text : Colors.textDim)
                                font.family: Colors.fontSans
                                font.pixelSize: 11
                                font.bold: wsBtn.isCurrent
                                scale: wsBtn.isCurrent ? 1.08 : 1.0

                                Behavior on color { ColorAnimation { duration: 150 } }
                                Behavior on scale {
                                    NumberAnimation {
                                        duration: 220
                                        easing.type: Easing.OutBack
                                        easing.overshoot: 1.2
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: wsMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                SwayService.activeWorkspaceName = wsBtn.wsName;
                                if (leftPill.screenName !== "") {
                                    var c = Object.assign({}, SwayService.activeWorkspaceByOutput);
                                    c[leftPill.screenName] = wsBtn.wsName;
                                    SwayService.activeWorkspaceByOutput = c;
                                }
                                SwayService.switchWorkspace(wsBtn.wsName);
                            }
                        }
                    }
                }
            }
        }
    }
}

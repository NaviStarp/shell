import QtQuick
import "../theme"

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property bool active: false
    property bool danger: false
    property bool compact: false
    property bool fitContent: false
    property int iconSize: compact ? 11 : 12
    property int labelSize: 10
    property bool boldLabel: compact

    signal clicked()

    implicitHeight: compact ? 24 : 32
    implicitWidth: contentRow.implicitWidth + (compact ? 14 : 20)
    width: fitContent ? implicitWidth : undefined
    height: implicitHeight
    radius: compact ? Colors.radiusSm : Colors.radiusMd
    clip: true

    color: {
        if (root.danger) {
            if (root.active) {
                return btnMouse.containsMouse ? Colors.dangerSurfaceHover : Colors.dangerSurface;
            }
            return btnMouse.containsMouse ? Colors.dangerSurface : (compact ? Colors.surfacePill : (Colors.isAurora ? Colors.surfaceCard : Colors.surface));
        }
        if (root.active) {
            return btnMouse.containsMouse ? Colors.primaryGlowHover : Colors.primaryGlow;
        }
        return btnMouse.containsMouse ? (compact ? Colors.hover : Colors.surfaceElevated) : (compact ? Colors.surfacePill : (Colors.isAurora ? Colors.surfaceCard : Colors.surface));
    }

    border.color: {
        if (root.danger && (root.active || btnMouse.containsMouse)) return Colors.danger;
        if (root.active) return Colors.primary;
        return btnMouse.containsMouse ? Colors.borderHover : Colors.border;
    }
    border.width: 1

    scale: compact
        ? (btnMouse.pressed ? 0.92 : (btnMouse.containsMouse ? 1.04 : 1.0))
        : (btnMouse.pressed ? 0.96 : 1.0)

    Behavior on scale {
        NumberAnimation {
            duration: btnMouse.pressed ? 60 : 140
            easing.type: Easing.OutBack
            easing.overshoot: 1.1
        }
    }
    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 120 } }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: compact ? 5 : 6

        Text {
            visible: root.icon !== ""
            text: root.icon
            color: {
                if (root.danger && (root.active || btnMouse.containsMouse)) return Colors.danger;
                if (root.active) return Colors.primary;
                if (compact) return btnMouse.containsMouse ? Colors.primary : Colors.textMuted;
                return Colors.primary;
            }
            font.family: Colors.fontMono
            font.pixelSize: root.iconSize
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            visible: root.label !== ""
            text: root.label
            color: {
                if (root.danger && (root.active || btnMouse.containsMouse)) return Colors.danger;
                if (compact) return btnMouse.containsMouse ? Colors.text : Colors.textMuted;
                return Colors.text;
            }
            font.family: Colors.fontSans
            font.pixelSize: root.labelSize
            font.bold: root.boldLabel
            font.weight: root.boldLabel ? Font.Bold : Font.Medium
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    AuroraSweepOverlay {
        id: sweep
    }

    MouseArea {
        id: btnMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: sweep.trigger(mouseX, mouseY)
        onClicked: root.clicked()
    }
}

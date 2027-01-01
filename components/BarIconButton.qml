import QtQuick
import QtQuick.Effects
import "../theme"

Rectangle {
    id: btnRoot

    property string icon: ""
    property color iconColor: Colors.textMuted
    property color activeColor: Colors.primary
    property bool isActive: false
    property bool danger: false
    signal clicked()
    signal rightClicked()
    signal middleClicked()

    readonly property bool isHovered: mouseArea.containsMouse
    readonly property bool isHighlighted: btnRoot.isActive || btnRoot.isHovered
    readonly property color accentColor: btnRoot.danger ? Colors.error : btnRoot.activeColor

    width: 26
    height: 24
    radius: Colors.radiusSm
    color: "transparent"
    border.width: 0

    // Icono con iluminación suave cuando está activo o en hover
    Item {
        id: iconContainer
        anchors.fill: parent

        layer.enabled: btnRoot.isHighlighted
        layer.smooth: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: btnRoot.accentColor
            shadowBlur: Colors.isLight ? 0.35 : 0.65
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
            shadowOpacity: btnRoot.isActive
                ? (Colors.isLight ? 0.35 : 0.90)
                : (Colors.isLight ? 0.25 : 0.72)
            shadowScale: 1.0
        }

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -1.5
            text: btnRoot.icon
            color: btnRoot.isHighlighted ? btnRoot.accentColor : btnRoot.iconColor
            font.family: Colors.fontMono
            font.pixelSize: 11
            scale: mouseArea.pressed ? 0.90 : (btnRoot.isActive ? 1.08 : (btnRoot.isHovered ? 1.05 : 1.0))

            Behavior on color { ColorAnimation { duration: 140 } }
            Behavior on scale {
                NumberAnimation {
                    duration: mouseArea.pressed ? 70 : 180
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.15
                }
            }
        }
    }

    // Barra horizontal inferior iluminada (mismo estilo que los workspaces)
    Item {
        id: activeBarContainer
        z: 3
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -3
        width: 28
        height: 10

        visible: opacity > 0.01
        opacity: btnRoot.isActive ? 1.0 : (btnRoot.isHovered ? 0.75 : 0.0)
        scale: mouseArea.pressed ? 0.88 : 1.0

        layer.enabled: !Colors.isLight && activeBarContainer.visible
        layer.smooth: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: btnRoot.accentColor
            shadowBlur: 0.6
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
            shadowOpacity: btnRoot.isActive ? 0.75 : 0.55
        }

        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on scale {
            NumberAnimation {
                duration: 80
                easing.type: Easing.OutBack
                easing.overshoot: 1.15
            }
        }

        Rectangle {
            anchors.centerIn: parent
            width: btnRoot.isActive ? 16 : (btnRoot.isHovered ? 12 : 4)
            height: 2
            radius: 1
            color: btnRoot.accentColor

            Behavior on width {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on color { ColorAnimation { duration: 140 } }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                btnRoot.rightClicked();
            } else if (mouse.button === Qt.MiddleButton) {
                btnRoot.middleClicked();
            } else {
                btnRoot.clicked();
            }
        }
    }
}

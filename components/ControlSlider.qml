import QtQuick
import "../theme"

Item {
    id: root

    property real value: 0
    property real from: 0
    property real to: 100
    property bool danger: false
    property color fillColor: danger ? Colors.danger : Colors.primary

    signal moved(real newValue)
    signal wheelStep(int delta)

    readonly property real ratio: {
        var span = root.to - root.from;
        if (span <= 0) return 0;
        return Math.max(0, Math.min(1.0, (root.value - root.from) / span));
    }

    implicitWidth: 160
    implicitHeight: 22

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        height: 6
        radius: 3
        color: Colors.surface
        border.color: Colors.border
        border.width: 1

        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            width: Math.max(0, Math.min(parent.width, parent.width * root.ratio))
            radius: 3
            color: root.fillColor

            Behavior on width {
                enabled: !sliderMouse.pressed
                NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
            }
        }
    }

    Rectangle {
        id: thumb
        x: Math.max(0, Math.min(root.width - width, (root.width - width) * root.ratio))
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: Colors.surface
        border.color: root.fillColor
        border.width: 2

        Behavior on x {
            enabled: !sliderMouse.pressed
            NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
        }
    }

    MouseArea {
        id: sliderMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        function emitFromX(posX) {
            if (root.width <= 0) return;
            var r = Math.max(0, Math.min(1.0, posX / root.width));
            root.moved(root.from + r * (root.to - root.from));
        }

        onPressed: mouse => emitFromX(mouse.x)
        onPositionChanged: mouse => {
            if (pressed) emitFromX(mouse.x);
        }
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0) root.wheelStep(1);
            else if (wheel.angleDelta.y < 0) root.wheelStep(-1);
        }
    }
}

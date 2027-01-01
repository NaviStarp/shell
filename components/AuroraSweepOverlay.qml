import QtQuick
import "../theme"

Item {
    id: root
    anchors.fill: parent
    clip: true
    enabled: false
    z: 5

    property color sweepColor: Colors.auroraGreen
    property string sweepDir: "left" // "left" | "right" | "top" | "bottom"
    property real sweepProgress: 0.0
    property bool sweeping: false

    readonly property bool isHorizontal: sweepDir === "left" || sweepDir === "right"
    readonly property real peakOpacity: {
        if (!sweeping) return 0.0;
        if (sweepProgress < 0.2) return sweepProgress / 0.2;
        return Math.max(0.0, 1.0 - (sweepProgress - 0.2) / 0.8);
    }

    function trigger(mx, my) {
        if (!Colors.enableAuroraSweep) return;
        var w = Math.max(1, root.width);
        var h = Math.max(1, root.height);
        var nx = (mx / w) - 0.5;
        var ny = (my / h) - 0.5;

        if (Math.abs(nx) > Math.abs(ny)) {
            root.sweepDir = nx < 0 ? "left" : "right";
        } else {
            root.sweepDir = ny < 0 ? "top" : "bottom";
        }

        root.sweepColor = Colors.nextSweepColor();
        sweepAnim.restart();
    }

    SequentialAnimation {
        id: sweepAnim
        PropertyAction { target: root; property: "sweeping"; value: true }
        NumberAnimation {
            target: root
            property: "sweepProgress"
            from: 0.0
            to: 1.0
            duration: 520
            easing.type: Easing.OutCubic
        }
        PropertyAction { target: root; property: "sweeping"; value: false }
    }

    Rectangle {
        id: sheen
        visible: root.sweeping && Colors.enableAuroraSweep
        opacity: root.peakOpacity

        width: root.isHorizontal ? root.width * 1.15 : root.width
        height: root.isHorizontal ? root.height : root.height * 1.15

        x: {
            if (!root.isHorizontal) return 0;
            var span = root.width + width;
            return root.sweepDir === "left"
                ? (-width + span * root.sweepProgress)
                : (root.width - span * root.sweepProgress);
        }
        y: {
            if (root.isHorizontal) return 0;
            var span = root.height + height;
            return root.sweepDir === "top"
                ? (-height + span * root.sweepProgress)
                : (root.height - span * root.sweepProgress);
        }

        gradient: Gradient {
            orientation: root.isHorizontal ? Gradient.Horizontal : Gradient.Vertical
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop {
                position: root.sweepDir === "left" || root.sweepDir === "top" ? 0.45 : 0.55
                color: Qt.rgba(root.sweepColor.r, root.sweepColor.g, root.sweepColor.b, Colors.sweepAlpha)
            }
            GradientStop {
                position: root.sweepDir === "left" || root.sweepDir === "top" ? 0.54 : 0.46
                color: Colors.isLight ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.08)
            }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}

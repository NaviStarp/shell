import QtQuick
import "../theme"

Item {
    id: root
    anchors.fill: parent
    clip: true
    enabled: false

    // Nivel 2 — Bruma polar suave anclada al borde superior (sin líneas ni mallas)
    Connections {
        target: Colors
        function onThemeIdChanged() {
            mistCanvas.requestPaint();
        }
    }

    Canvas {
        id: mistCanvas
        anchors.fill: parent
        visible: Colors.showAuroraMist
        renderTarget: Canvas.FramebufferObject

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (!Colors.showAuroraMist || width <= 0 || height <= 0) return;

            var c = Colors.auroraGreen;
            var r = Math.round(c.r * 255);
            var g = Math.round(c.g * 255);
            var b = Math.round(c.b * 255);
            var a = Colors.mistAlpha;

            // Elipse 75% x 42% centrada en (50%, -10%)
            var rx = width * 0.75;
            var ry = Math.max(height * 0.42, 1);
            var cx = width * 0.5;
            var cy = -height * 0.10;

            ctx.save();
            ctx.translate(cx, cy);
            ctx.scale(1.0, ry / Math.max(rx, 1));
            var grad = ctx.createRadialGradient(0, 0, 0, 0, 0, rx);
            grad.addColorStop(0.0, "rgba(" + r + ", " + g + ", " + b + ", " + a.toFixed(4) + ")");
            grad.addColorStop(0.72, "rgba(" + r + ", " + g + ", " + b + ", 0.0)");
            grad.addColorStop(1.0, "rgba(" + r + ", " + g + ", " + b + ", 0.0)");
            ctx.fillStyle = grad;
            ctx.beginPath();
            ctx.arc(0, 0, rx, 0, Math.PI * 2);
            ctx.fill();
            ctx.restore();
        }
    }
}

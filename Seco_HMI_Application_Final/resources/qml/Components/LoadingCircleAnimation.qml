import QtQuick 2.15
import Themes 1.0

Rectangle {
    id: loadingCircle

    property bool isAnimationRunning: false

    RotationAnimator on rotation {
        from: 0
        to: 360
        duration: 1000
        loops: Animation.Infinite
        running: loadingCircle.isAnimationRunning
    }

    Canvas {
        id: arcCanvas
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);

            var radius = width / 3;
            var cx = width / 2;
            var cy = height / 2;

            ctx.beginPath();
            ctx.lineWidth = width / 8;
            ctx.strokeStyle = DefaultTheme.loadingCircleAnimationColor;
            ctx.shadowBlur = 0;
            ctx.shadowColor = DefaultTheme.textColor
            ctx.arc(cx, cy, radius, 0, Math.PI * 2, false);
            ctx.stroke();

            ctx.beginPath();
            ctx.lineWidth = width / 8;
            ctx.strokeStyle = "#0d0e0e";
            ctx.shadowBlur = 0;
            ctx.shadowColor = DefaultTheme.textColor
            ctx.arc(cx, cy, radius, 0, Math.PI / 2, false);
            ctx.stroke();
        }

        Component.onCompleted: requestPaint()
    }
}

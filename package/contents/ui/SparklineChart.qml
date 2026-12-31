import QtQuick

Rectangle {
    id: chartRoot

    property var cpuHistory: []
    property var gpuHistory: []
    property color cpuColor: "#38bdf8"
    property color gpuColor: "#a78bfa"
    property string gpuName: "GPU"
    property string historyLabel: "HISTORY"

    radius: 12
    color: Qt.rgba(1, 1, 1, 0.04)
    border.color: Qt.rgba(1, 1, 1, 0.075)
    border.width: 1
    implicitHeight: 68

    function repaint() {
        sparkCanvas.requestPaint()
    }

    onCpuColorChanged: sparkCanvas.requestPaint()
    onGpuColorChanged: sparkCanvas.requestPaint()

    Row {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: 6
        anchors.leftMargin: 10
        spacing: 10
        z: 2

        Row {
            spacing: 4
            Rectangle { width: 7; height: 7; radius: 3.5; color: chartRoot.cpuColor; anchors.verticalCenter: parent.verticalCenter }
            Text { text: "CPU"; color: Qt.rgba(0.886, 0.910, 0.941, 0.70); font.pixelSize: 11; font.weight: Font.Medium }
        }
        Row {
            spacing: 4
            Rectangle { width: 7; height: 7; radius: 3.5; color: chartRoot.gpuColor; anchors.verticalCenter: parent.verticalCenter }
            Text { text: chartRoot.gpuName; color: Qt.rgba(0.886, 0.910, 0.941, 0.70); font.pixelSize: 11; font.weight: Font.Medium }
        }
    }

    Text {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 6
        anchors.rightMargin: 10
        text: chartRoot.historyLabel
        color: Qt.rgba(0.796, 0.835, 0.882, 0.42)
        font.pixelSize: 10
        font.weight: Font.DemiBold
        font.letterSpacing: 0.9
        z: 2
    }

    Canvas {
        id: sparkCanvas
        anchors.fill: parent
        anchors.topMargin: 22
        anchors.bottomMargin: 6
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        function rgbaStr(c, a) {
            return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")"
        }

        function drawSeries(ctx, arr, col, w, h) {
            if (!arr || arr.length < 2) return
            var n = arr.length
            var step = w / (n - 1)

            // Gradient fill
            var grad = ctx.createLinearGradient(0, 0, 0, h)
            grad.addColorStop(0, rgbaStr(col, 0.28))
            grad.addColorStop(1, rgbaStr(col, 0.0))

            ctx.beginPath()
            for (var i = 0; i < n; i++) {
                var x = i * step
                var v = Math.max(0, Math.min(100, arr[i]))
                var y = h - 2 - (v / 100.0) * (h - 5)
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.lineTo(w, h)
            ctx.lineTo(0, h)
            ctx.closePath()
            ctx.fillStyle = grad
            ctx.fill()

            // Stroke line
            ctx.beginPath()
            for (var j = 0; j < n; j++) {
                var lx = j * step
                var lv = Math.max(0, Math.min(100, arr[j]))
                var ly = h - 2 - (lv / 100.0) * (h - 5)
                if (j === 0) ctx.moveTo(lx, ly)
                else ctx.lineTo(lx, ly)
            }
            ctx.strokeStyle = rgbaStr(col, 1.0)
            ctx.lineWidth = 1.8
            ctx.lineJoin = "round"
            ctx.lineCap = "round"
            ctx.stroke()
        }

        onPaint: {
            if (width <= 0 || height <= 0) return
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            // Subtle 50% horizontal guide line
            ctx.beginPath()
            ctx.moveTo(0, height * 0.5)
            ctx.lineTo(width, height * 0.5)
            ctx.strokeStyle = "rgba(255, 255, 255, 0.07)"
            ctx.lineWidth = 1
            ctx.stroke()

            drawSeries(ctx, chartRoot.gpuHistory, chartRoot.gpuColor, width, height)
            drawSeries(ctx, chartRoot.cpuHistory, chartRoot.cpuColor, width, height)
        }
    }
}

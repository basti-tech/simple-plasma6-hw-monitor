import QtQuick

Item {
    id: iconRoot

    property string name: ""
    property color iconColor: "#cbd5e1"
    property int size: 14

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    onNameChanged: iconCanvas.requestPaint()
    onIconColorChanged: iconCanvas.requestPaint()
    onSizeChanged: iconCanvas.requestPaint()

    Canvas {
        id: iconCanvas
        anchors.fill: parent
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        function rgbaStr(c, a) {
            return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")"
        }

        onPaint: {
            if (width <= 0 || height <= 0) return
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)

            var s = Math.min(width, height)
            var sc = s / 24.0
            ctx.save()
            ctx.scale(sc, sc)

            var col = rgbaStr(iconRoot.iconColor, 1.0)
            ctx.strokeStyle = col
            ctx.fillStyle = col
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            ctx.lineJoin = "round"

            var n = iconRoot.name

            if (n === "cachyos") {
                // Sleek hexagon + stylized C
                ctx.beginPath()
                ctx.moveTo(12, 2.5)
                ctx.lineTo(20.5, 7.2)
                ctx.lineTo(20.5, 16.8)
                ctx.lineTo(12, 21.5)
                ctx.lineTo(3.5, 16.8)
                ctx.lineTo(3.5, 7.2)
                ctx.closePath()
                ctx.stroke()

                ctx.beginPath()
                ctx.arc(12, 12, 4.3, Math.PI * 0.25, Math.PI * 1.75, false)
                ctx.stroke()
            } else if (n === "amd") {
                // Clean geometric AMD arrow mark
                ctx.beginPath()
                ctx.moveTo(4.5, 4.5)
                ctx.lineTo(19.5, 4.5)
                ctx.lineTo(19.5, 19.5)
                ctx.lineTo(15.2, 15.2)
                ctx.lineTo(15.2, 8.8)
                ctx.lineTo(8.8, 8.8)
                ctx.closePath()
                ctx.fill()

                ctx.beginPath()
                ctx.moveTo(4.5, 19.5)
                ctx.lineTo(4.5, 13.0)
                ctx.lineTo(8.6, 8.9)
                ctx.lineTo(8.6, 15.4)
                ctx.lineTo(15.1, 15.4)
                ctx.lineTo(11.0, 19.5)
                ctx.closePath()
                ctx.fill()
            } else if (n === "gpu") {
                // Minimal dual-fan graphics card outline
                ctx.beginPath()
                ctx.roundedRect(2.5, 6.0, 19.0, 12.0, 2.5, 2.5)
                ctx.stroke()

                ctx.beginPath()
                ctx.arc(8.5, 12.0, 2.7, 0, Math.PI * 2)
                ctx.stroke()

                ctx.beginPath()
                ctx.arc(15.5, 12.0, 2.7, 0, Math.PI * 2)
                ctx.stroke()
            } else if (n === "ram") {
                // Minimal DDR5 memory stick
                ctx.beginPath()
                ctx.roundedRect(3.0, 6.5, 18.0, 9.5, 2.0, 2.0)
                ctx.stroke()

                // Chips
                ctx.fillRect(6.0, 9.5, 3.0, 3.5)
                ctx.fillRect(10.5, 9.5, 3.0, 3.5)
                ctx.fillRect(15.0, 9.5, 3.0, 3.5)

                // Pins
                ctx.beginPath()
                ctx.moveTo(6.5, 16.0); ctx.lineTo(6.5, 19.0)
                ctx.moveTo(10.5, 16.0); ctx.lineTo(10.5, 19.0)
                ctx.moveTo(14.0, 16.0); ctx.lineTo(14.0, 19.0)
                ctx.moveTo(17.5, 16.0); ctx.lineTo(17.5, 19.0)
                ctx.stroke()
            } else if (n === "nvme") {
                // Minimal M.2 NVMe drive
                ctx.beginPath()
                ctx.roundedRect(2.5, 7.0, 19.0, 10.0, 2.0, 2.0)
                ctx.stroke()

                ctx.beginPath()
                ctx.rect(6.5, 10.0, 4.2, 4.2)
                ctx.stroke()

                ctx.beginPath()
                ctx.moveTo(13.8, 10.3); ctx.lineTo(18.0, 10.3)
                ctx.moveTo(13.8, 13.7); ctx.lineTo(18.0, 13.7)
                ctx.stroke()
            } else if (n === "temp") {
                // Minimalist thermometer
                ctx.beginPath()
                ctx.moveTo(10.0, 14.0)
                ctx.lineTo(10.0, 5.2)
                ctx.arc(12.0, 5.2, 2.0, Math.PI, 0, false)
                ctx.lineTo(14.0, 14.0)
                ctx.arc(12.0, 17.2, 3.8, -Math.PI * 0.32, Math.PI * 1.32, false)
                ctx.closePath()
                ctx.stroke()

                ctx.beginPath()
                ctx.arc(12.0, 17.2, 1.7, 0, Math.PI * 2)
                ctx.fill()
            } else if (n === "fan") {
                // Crisp 4-blade fan
                ctx.lineWidth = 1.8
                for (var i = 0; i < 4; i++) {
                    ctx.save()
                    ctx.translate(12, 12)
                    ctx.rotate(i * Math.PI / 2)
                    ctx.beginPath()
                    ctx.moveTo(0, 0)
                    ctx.bezierCurveTo(3.5, -2.5, 7.5, -6.5, 2.5, -8.5)
                    ctx.bezierCurveTo(-1.0, -9.5, -2.5, -4.5, 0, 0)
                    ctx.stroke()
                    ctx.restore()
                }
                ctx.beginPath()
                ctx.arc(12, 12, 2.0, 0, Math.PI * 2)
                ctx.fill()
            } else if (n === "bolt") {
                // Minimal power/voltage bolt
                ctx.beginPath()
                ctx.moveTo(13.5, 3.0)
                ctx.lineTo(6.0, 13.2)
                ctx.lineTo(11.8, 13.2)
                ctx.lineTo(10.5, 21.0)
                ctx.lineTo(18.0, 10.8)
                ctx.lineTo(12.2, 10.8)
                ctx.closePath()
                ctx.stroke()
            } else if (n === "peak") {
                // Clean mountain peak / max spike
                ctx.beginPath()
                ctx.moveTo(3.0, 18.0)
                ctx.lineTo(9.5, 7.5)
                ctx.lineTo(14.0, 14.0)
                ctx.lineTo(16.8, 10.2)
                ctx.lineTo(21.0, 18.0)
                ctx.stroke()
            } else if (n === "net") {
                // Compact up/down arrows
                ctx.beginPath()
                ctx.moveTo(8.0, 5.0); ctx.lineTo(8.0, 18.5)
                ctx.moveTo(4.8, 15.2); ctx.lineTo(8.0, 18.5); ctx.lineTo(11.2, 15.2)
                ctx.moveTo(16.0, 19.0); ctx.lineTo(16.0, 5.5)
                ctx.moveTo(12.8, 8.8); ctx.lineTo(16.0, 5.5); ctx.lineTo(19.2, 8.8)
                ctx.stroke()
            } else if (n === "disk") {
                // Minimal drive I/O
                ctx.beginPath()
                ctx.roundedRect(3.5, 5.0, 17.0, 14.0, 2.5, 2.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.5, 14.2); ctx.lineTo(20.5, 14.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.arc(16.5, 16.6, 1.0, 0, Math.PI * 2)
                ctx.fill()
            }

            ctx.restore()
        }
    }
}

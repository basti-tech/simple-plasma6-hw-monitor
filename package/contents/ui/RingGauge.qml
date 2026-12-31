import QtQuick
import QtQuick.Layouts

Item {
    id: gauge

    property real value: 0           // 0..100
    property string label: "CPU"
    property string primaryDetail: "-- °C"
    property string secondaryDetail: ""
    property color accentColor: "#38bdf8"
    property real temperature: 0     // optional for warm-tint warning
    property real ringSize: 108
    property string iconName: ""
    property bool showIcon: true

    property real animatedValue: Math.max(0, Math.min(100, value))
    Behavior on animatedValue {
        NumberAnimation { duration: 480; easing.type: Easing.OutCubic }
    }

    readonly property color effectiveColor: {
        if (temperature >= 88) return "#fb7185"
        if (temperature >= 76) return "#fbbf24"
        return accentColor
    }

    implicitWidth: 132
    implicitHeight: 148

    function rgbaStr(c, a) {
        return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + a + ")"
    }

    onAnimatedValueChanged: canvas.requestPaint()
    onEffectiveColorChanged: canvas.requestPaint()

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        Item {
            Layout.alignment: Qt.AlignHCenter
            width: gauge.ringSize
            height: gauge.ringSize

            Canvas {
                id: canvas
                anchors.fill: parent
                antialiasing: true
                renderStrategy: Canvas.Cooperative

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    if (width <= 0 || height <= 0) return
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)

                    var cx = width / 2
                    var cy = height / 2
                    var lineW = Math.max(6, Math.round(width * 0.072))
                    var r = (Math.min(width, height) / 2) - lineW - 4
                    var startAngle = Math.PI * 0.75
                    var fullSweep = Math.PI * 1.5
                    var endTrack = startAngle + fullSweep
                    var frac = Math.max(0.012, Math.min(1, gauge.animatedValue / 100.0))
                    var endVal = startAngle + fullSweep * frac

                    // Background track arc (270-degree modern dial)
                    ctx.beginPath()
                    ctx.arc(cx, cy, r, startAngle, endTrack, false)
                    ctx.strokeStyle = "rgba(255, 255, 255, 0.10)"
                    ctx.lineWidth = lineW
                    ctx.lineCap = "round"
                    ctx.stroke()

                    // Soft glow halo behind active arc
                    var c = gauge.effectiveColor
                    ctx.beginPath()
                    ctx.arc(cx, cy, r, startAngle, endVal, false)
                    ctx.strokeStyle = gauge.rgbaStr(c, 0.24)
                    ctx.lineWidth = lineW + 6
                    ctx.lineCap = "round"
                    ctx.stroke()

                    // Crisp active arc
                    ctx.beginPath()
                    ctx.arc(cx, cy, r, startAngle, endVal, false)
                    ctx.strokeStyle = gauge.rgbaStr(c, 1.0)
                    ctx.lineWidth = lineW
                    ctx.lineCap = "round"
                    ctx.stroke()
                }
            }

            // Center readout
            Column {
                anchors.centerIn: parent
                spacing: 1

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Math.round(gauge.animatedValue) + "%"
                    color: "#f8fafc"
                    font.pixelSize: Math.max(18, Math.round(gauge.ringSize * 0.20))
                    font.weight: Font.DemiBold
                    font.family: "monospace"
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: gauge.label
                    color: Qt.rgba(0.886, 0.910, 0.941, 0.68)
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    font.letterSpacing: 0.8
                }
            }
        }

        // Pill below ring with Temp + Clock/Watt
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            radius: 9
            color: Qt.rgba(1, 1, 1, 0.055)
            border.color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            implicitWidth: detailRow.implicitWidth + 16
            implicitHeight: 24

            Row {
                id: detailRow
                anchors.centerIn: parent
                spacing: 6

                HwIcon {
                    visible: gauge.showIcon && gauge.iconName.length > 0
                    name: gauge.iconName
                    iconColor: gauge.effectiveColor
                    size: 13
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    visible: !(gauge.showIcon && gauge.iconName.length > 0)
                    width: 6
                    height: 6
                    radius: 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: gauge.effectiveColor
                }

                Text {
                    text: gauge.primaryDetail
                    color: "#f1f5f9"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.family: "monospace"
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: gauge.secondaryDetail.length > 0
                    text: "·"
                    color: Qt.rgba(0.796, 0.835, 0.882, 0.45)
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    visible: gauge.secondaryDetail.length > 0
                    text: gauge.secondaryDetail
                    color: Qt.rgba(0.796, 0.835, 0.882, 0.78)
                    font.pixelSize: 11
                    font.family: "monospace"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}

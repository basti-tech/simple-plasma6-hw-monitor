import QtQuick
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors

Rectangle {
    id: eqRoot

    property int threadCount: 32
    property int rateLimit: 1000
    property bool active: true
    property color barColor: "#38bdf8"
    property string titleLabel: "CPU CORES"

    radius: 11
    color: Qt.rgba(1, 1, 1, 0.04)
    border.color: Qt.rgba(1, 1, 1, 0.075)
    border.width: 1
    implicitHeight: 44

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.topMargin: 5
        anchors.bottomMargin: 6
        spacing: 4

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: eqRoot.titleLabel + " (" + eqRoot.threadCount + "T)"
                color: Qt.rgba(0.796, 0.835, 0.882, 0.56)
                font.pixelSize: 10
                font.weight: Font.DemiBold
                font.letterSpacing: 0.7
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "LIVE"
                color: Qt.rgba(eqRoot.barColor.r, eqRoot.barColor.g, eqRoot.barColor.b, 0.85)
                font.pixelSize: 9
                font.weight: Font.Bold
                font.letterSpacing: 0.8
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 2

            Repeater {
                model: eqRoot.threadCount

                Item {
                    id: coreCell
                    Layout.fillWidth: true
                    Layout.minimumWidth: 2
                    Layout.fillHeight: true

                    Sensors.Sensor {
                        id: coreSensor
                        sensorId: "cpu/cpu" + index + "/usage"
                        updateRateLimit: eqRoot.rateLimit
                        enabled: eqRoot.active
                    }

                    readonly property real pct: {
                        var v = Number(coreSensor.value)
                        return isFinite(v) ? Math.max(0, Math.min(100, v)) : 0
                    }

                    property real animPct: pct
                    Behavior on animPct {
                        NumberAnimation { duration: 360; easing.type: Easing.OutCubic }
                    }

                    // Faint track
                    Rectangle {
                        anchors.fill: parent
                        radius: 2
                        color: Qt.rgba(1, 1, 1, 0.05)
                    }

                    // Active bar from bottom
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: Math.max(2, parent.height * (coreCell.animPct / 100.0))
                        radius: 2
                        color: {
                            if (coreCell.animPct >= 85) return "#fb7185"
                            if (coreCell.animPct >= 60) return "#fbbf24"
                            return eqRoot.barColor
                        }
                    }
                }
            }
        }
    }
}

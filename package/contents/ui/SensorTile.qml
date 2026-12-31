import QtQuick
import QtQuick.Layouts

Rectangle {
    id: tile

    property string label: "Sensor"
    property string valueText: "--"
    property string subText: ""
    property color dotColor: "#38bdf8"
    property string iconName: ""
    property bool showIcon: true

    radius: 11
    color: Qt.rgba(1, 1, 1, 0.045)
    border.color: Qt.rgba(1, 1, 1, 0.075)
    border.width: 1
    implicitHeight: 54

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.topMargin: 7
        anchors.bottomMargin: 7
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            spacing: 5

            HwIcon {
                visible: tile.showIcon && tile.iconName.length > 0
                name: tile.iconName
                iconColor: tile.dotColor
                size: 13
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                visible: !(tile.showIcon && tile.iconName.length > 0)
                width: 6
                height: 6
                radius: 3
                color: tile.dotColor
            }

            Text {
                text: tile.label
                color: Qt.rgba(0.796, 0.835, 0.882, 0.72)
                font.pixelSize: 11
                font.weight: Font.Medium
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                text: tile.valueText
                color: "#f8fafc"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                font.family: "monospace"
            }

            Item { Layout.fillWidth: true }

            Text {
                visible: tile.subText.length > 0
                text: tile.subText
                color: Qt.rgba(0.796, 0.835, 0.882, 0.58)
                font.pixelSize: 10
                font.family: "monospace"
                elide: Text.ElideRight
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: barRoot
    spacing: 5

    property string label: "RAM"
    property string valueText: "0 / 0 GiB"
    property string badgeText: ""
    property real percent: 0
    property color barColor: "#34d399"
    property string iconName: ""
    property bool showIcon: true

    property real animatedPercent: Math.max(0, Math.min(100, percent))
    Behavior on animatedPercent {
        NumberAnimation { duration: 450; easing.type: Easing.OutCubic }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        HwIcon {
            visible: barRoot.showIcon && barRoot.iconName.length > 0
            name: barRoot.iconName
            iconColor: Qt.rgba(0.796, 0.835, 0.882, 0.72)
            size: 13
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: barRoot.label
            color: Qt.rgba(0.886, 0.910, 0.941, 0.85)
            font.pixelSize: 12
            font.weight: Font.Medium
        }

        Rectangle {
            visible: barRoot.badgeText.length > 0
            radius: 5
            color: Qt.rgba(1, 1, 1, 0.06)
            border.color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            implicitWidth: badgeLbl.implicitWidth + 10
            implicitHeight: 17

            Text {
                id: badgeLbl
                anchors.centerIn: parent
                text: barRoot.badgeText
                color: Qt.rgba(0.796, 0.835, 0.882, 0.78)
                font.pixelSize: 10
                font.family: "monospace"
            }
        }

        Item { Layout.fillWidth: true }

        Text {
            text: barRoot.valueText
            color: "#f1f5f9"
            font.pixelSize: 12
            font.family: "monospace"
            font.weight: Font.Medium
        }
    }

    Rectangle {
        Layout.fillWidth: true
        height: 6
        radius: 3
        color: Qt.rgba(1, 1, 1, 0.09)
        clip: true

        Rectangle {
            height: parent.height
            width: Math.max(barRoot.animatedPercent > 0.5 ? 6 : 0, parent.width * (barRoot.animatedPercent / 100.0))
            radius: 3
            color: barRoot.barColor
        }
    }
}

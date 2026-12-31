import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid
import "LocalDefaults.js" as Defaults
import "I18n.js" as I18n

KCM.SimpleKCM {
    id: sensorsPage

    property alias cfg_cpuTempSensor: cpuTempField.text
    property alias cfg_gpuPrefix: gpuPrefixField.text
    property alias cfg_gpuHotspotSensor: gpuHotField.text
    property alias cfg_gpuMemTempSensor: gpuMemField.text
    property alias cfg_diskPrefix: diskPrefixField.text
    property alias cfg_nvmeTempSensor: nvmeField.text
    property alias cfg_ramTemp1Sensor: ram1Field.text
    property alias cfg_ramTemp2Sensor: ram2Field.text
    property alias cfg_fanPumpSensor: fanPumpField.text
    property alias cfg_fan1Sensor: fan1Field.text
    property alias cfg_fan2Sensor: fan2Field.text
    property alias cfg_fan3Sensor: fan3Field.text

    readonly property int langMode: (typeof Plasmoid !== "undefined" && Plasmoid && Plasmoid.configuration && Plasmoid.configuration.language) ? Plasmoid.configuration.language : 0
    function tr(key) { return I18n.tr(key, sensorsPage.langMode) }

    Kirigami.FormLayout {
        QQC2.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: sensorsPage.tr("cfgSensorsHint")
            opacity: 0.78
            font.pixelSize: 12
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: sensorsPage.tr("cfgSecCpuGpu")
        }

        QQC2.TextField {
            id: cpuTempField
            Kirigami.FormData.label: sensorsPage.tr("cfgCpuTemp")
            placeholderText: Defaults.cpuTempSensor || "cpu/all/maximumTemperature"
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: gpuPrefixField
            Kirigami.FormData.label: sensorsPage.tr("cfgGpuPrefix")
            placeholderText: Defaults.gpuPrefix || "gpu/gpu0"
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: gpuHotField
            Kirigami.FormData.label: sensorsPage.tr("cfgGpuHot")
            placeholderText: Defaults.gpuHotspotSensor || "Auto (<GPU>/temp2)"
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: gpuMemField
            Kirigami.FormData.label: sensorsPage.tr("cfgGpuMemT")
            placeholderText: Defaults.gpuMemTempSensor || "Auto (<GPU>/temp3)"
            Layout.fillWidth: true
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: sensorsPage.tr("cfgSecStorage")
        }

        QQC2.TextField {
            id: diskPrefixField
            Kirigami.FormData.label: sensorsPage.tr("cfgDiskPrefix")
            placeholderText: Defaults.diskPrefix || "disk/all"
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: nvmeField
            Kirigami.FormData.label: sensorsPage.tr("cfgNvmeTemp")
            placeholderText: Defaults.nvmeTempSensor || (sensorsPage.tr("cfgEgPrefix") + " lmsensors/nvme-pci-0400/temp1")
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: ram1Field
            Kirigami.FormData.label: sensorsPage.tr("cfgRam1Temp")
            placeholderText: Defaults.ramTemp1Sensor || (sensorsPage.tr("cfgEgPrefix") + " lmsensors/spd5118-i2c-1-51/temp1")
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: ram2Field
            Kirigami.FormData.label: sensorsPage.tr("cfgRam2Temp")
            placeholderText: Defaults.ramTemp2Sensor || (sensorsPage.tr("cfgEgPrefix") + " lmsensors/spd5118-i2c-1-53/temp1")
            Layout.fillWidth: true
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: sensorsPage.tr("cfgSecCooling")
        }

        QQC2.TextField {
            id: fanPumpField
            Kirigami.FormData.label: sensorsPage.tr("cfgPump")
            placeholderText: Defaults.fanPumpSensor || (sensorsPage.tr("cfgEgPrefix") + " lmsensors/nct6687-isa-0a20/fan2")
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: fan1Field
            Kirigami.FormData.label: sensorsPage.tr("cfgFan1")
            placeholderText: Defaults.fan1Sensor || (sensorsPage.tr("cfgEgPrefix") + " lmsensors/nct6687-isa-0a20/fan3")
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: fan2Field
            Kirigami.FormData.label: sensorsPage.tr("cfgFan2")
            placeholderText: Defaults.fan2Sensor || (sensorsPage.tr("cfgEgPrefix") + " lmsensors/nct6687-isa-0a20/fan4")
            Layout.fillWidth: true
        }

        QQC2.TextField {
            id: fan3Field
            Kirigami.FormData.label: sensorsPage.tr("cfgFan3")
            placeholderText: Defaults.fan3Sensor || (sensorsPage.tr("cfgEgPrefix") + " lmsensors/nct6687-isa-0a20/fan6")
            Layout.fillWidth: true
        }
    }
}

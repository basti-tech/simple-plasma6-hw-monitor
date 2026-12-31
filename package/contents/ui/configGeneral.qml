import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "I18n.js" as I18n

KCM.SimpleKCM {
    id: configPage

    property int cfg_language: 0
    property alias cfg_headerTitle: titleField.text
    property alias cfg_gpuLabel: gpuField.text
    property int cfg_bgOpacity: 72
    property int cfg_colorTheme: 0
    property int cfg_updateIntervalMs: 1000
    property alias cfg_showCores: coresCheck.checked
    property alias cfg_showGraph: graphCheck.checked
    property alias cfg_showDisk: diskCheck.checked
    property alias cfg_showSensors: sensorsCheck.checked
    property alias cfg_showNetwork: netCheck.checked
    property alias cfg_showDiskIo: diskIoCheck.checked
    property alias cfg_showRamTemp: ramTempCheck.checked
    property alias cfg_showUptime: uptimeCheck.checked
    property alias cfg_showIcons: iconsCheck.checked

    function tr(key) { return I18n.tr(key, configPage.cfg_language) }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: langCombo
            Kirigami.FormData.label: configPage.tr("cfgLanguage")
            model: [
                configPage.tr("cfgLangAuto"),
                "English",
                "Deutsch"
            ]
            currentIndex: configPage.cfg_language
            onActivated: configPage.cfg_language = currentIndex
        }

        QQC2.TextField {
            id: titleField
            Kirigami.FormData.label: configPage.tr("cfgTitle")
            placeholderText: "SYSTEM"
        }

        QQC2.TextField {
            id: gpuField
            Kirigami.FormData.label: configPage.tr("cfgGpuName")
            placeholderText: configPage.tr("cfgGpuPh")
        }

        QQC2.ComboBox {
            id: themeCombo
            Kirigami.FormData.label: configPage.tr("cfgTheme")
            model: [
                configPage.tr("cfgTheme0"),
                configPage.tr("cfgTheme1"),
                configPage.tr("cfgTheme2"),
                configPage.tr("cfgTheme3")
            ]
            currentIndex: configPage.cfg_colorTheme
            onActivated: configPage.cfg_colorTheme = currentIndex
        }

        RowLayout {
            Kirigami.FormData.label: configPage.tr("cfgOpacity")
            spacing: 10

            QQC2.Slider {
                id: opacitySlider
                from: 0
                to: 95
                stepSize: 1
                value: configPage.cfg_bgOpacity
                onMoved: configPage.cfg_bgOpacity = Math.round(value)
                Layout.preferredWidth: 160
            }

            QQC2.Label {
                text: configPage.cfg_bgOpacity + " %"
                font.family: "monospace"
            }
        }

        QQC2.ComboBox {
            id: rateCombo
            Kirigami.FormData.label: configPage.tr("cfgInterval")
            model: [
                configPage.tr("cfgRateFast"),
                configPage.tr("cfgRateStd"),
                configPage.tr("cfgRateEco")
            ]
            readonly property var values: [500, 1000, 2000]
            currentIndex: {
                var idx = values.indexOf(configPage.cfg_updateIntervalMs)
                return idx >= 0 ? idx : 1
            }
            onActivated: configPage.cfg_updateIntervalMs = values[currentIndex]
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: configPage.tr("cfgVisibleSec")
        }

        QQC2.CheckBox {
            id: iconsCheck
            text: configPage.tr("cfgShowIcons")
        }

        QQC2.CheckBox {
            id: uptimeCheck
            text: configPage.tr("cfgShowUptime")
        }

        QQC2.CheckBox {
            id: coresCheck
            text: configPage.tr("cfgShowCores")
        }

        QQC2.CheckBox {
            id: graphCheck
            text: configPage.tr("cfgShowGraph")
        }

        QQC2.CheckBox {
            id: diskCheck
            text: configPage.tr("cfgShowDisk")
        }

        QQC2.CheckBox {
            id: sensorsCheck
            text: configPage.tr("cfgShowSensors")
        }

        QQC2.CheckBox {
            id: ramTempCheck
            text: configPage.tr("cfgShowRamTemp")
        }

        QQC2.CheckBox {
            id: netCheck
            text: configPage.tr("cfgShowNet")
        }

        QQC2.CheckBox {
            id: diskIoCheck
            text: configPage.tr("cfgShowDiskIo")
        }
    }
}

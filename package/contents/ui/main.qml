import QtQuick
import QtQuick.Layouts

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.ksysguard.sensors as Sensors
import "LocalDefaults.js" as Defaults
import "I18n.js" as I18n

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : compactRepresentation

    readonly property int rateLimit: Math.max(500, Plasmoid.configuration.updateIntervalMs || 1000)
    readonly property int langMode: Plasmoid.configuration.language || 0
    function tr(key) { return I18n.tr(key, root.langMode) }

    // Resolved sensor IDs: User UI setting -> LocalDefaults.js -> Generic fallback
    function pickSensor(cfgVal, defVal, fallback) {
        var s = cfgVal ? String(cfgVal).trim() : ""
        if (s.length > 0) return s
        var d = defVal ? String(defVal).trim() : ""
        if (d.length > 0) return d
        return fallback || ""
    }

    readonly property string idCpuTemp: pickSensor(Plasmoid.configuration.cpuTempSensor, Defaults.cpuTempSensor, "cpu/all/maximumTemperature")
    readonly property string idGpuPrefix: pickSensor(Plasmoid.configuration.gpuPrefix, Defaults.gpuPrefix, "gpu/gpu0").replace(/\/+$/, "")
    readonly property string idGpuHotspot: pickSensor(Plasmoid.configuration.gpuHotspotSensor, Defaults.gpuHotspotSensor, idGpuPrefix + "/temp2")
    readonly property string idGpuMemTemp: pickSensor(Plasmoid.configuration.gpuMemTempSensor, Defaults.gpuMemTempSensor, idGpuPrefix + "/temp3")
    readonly property string idDiskPrefix: pickSensor(Plasmoid.configuration.diskPrefix, Defaults.diskPrefix, "disk/all").replace(/\/+$/, "")
    readonly property string idNvmeTemp: pickSensor(Plasmoid.configuration.nvmeTempSensor, Defaults.nvmeTempSensor, "")
    readonly property string idRamTemp1: pickSensor(Plasmoid.configuration.ramTemp1Sensor, Defaults.ramTemp1Sensor, "")
    readonly property string idRamTemp2: pickSensor(Plasmoid.configuration.ramTemp2Sensor, Defaults.ramTemp2Sensor, "")
    readonly property string idFanPump: pickSensor(Plasmoid.configuration.fanPumpSensor, Defaults.fanPumpSensor, "")
    readonly property string idFan1: pickSensor(Plasmoid.configuration.fan1Sensor, Defaults.fan1Sensor, "")
    readonly property string idFan2: pickSensor(Plasmoid.configuration.fan2Sensor, Defaults.fan2Sensor, "")
    readonly property string idFan3: pickSensor(Plasmoid.configuration.fan3Sensor, Defaults.fan3Sensor, "")

    // Color themes: [cpu, gpu, ram, vram, disk]
    readonly property var themes: [
        { cpu: "#38bdf8", gpu: "#a78bfa", ram: "#34d399", vram: "#c084fc", disk: "#60a5fa" }, // Aurora
        { cpu: "#22d3ee", gpu: "#f472b6", ram: "#a78bfa", vram: "#fb7185", disk: "#38bdf8" }, // Cyber
        { cpu: "#34d399", gpu: "#fbbf24", ram: "#2dd4bf", vram: "#fb923c", disk: "#a3e635" }, // Smaragd
        { cpu: "#7dd3fc", gpu: "#e2e8f0", ram: "#93c5fd", vram: "#cbd5e1", disk: "#bae6fd" }  // Ice
    ]
    readonly property var palette: themes[Math.max(0, Math.min(themes.length - 1, Plasmoid.configuration.colorTheme || 0))]
    readonly property color cpuColor: palette.cpu
    readonly property color gpuColor: palette.gpu
    readonly property color ramColor: palette.ram
    readonly property color vramColor: palette.vram
    readonly property color diskColor: palette.disk

    // Interactive UI state
    property int activeTab: 0         // 0 = Übersicht, 1 = Details
    property bool collapsed: false    // Floating compact pill mode
    readonly property bool iconsEnabled: Plasmoid.configuration.showIcons ?? true

    // Session Peak Tracking
    property real peakCpuTemp: 0
    property real peakCpuPct: 0
    property real peakGpuHot: 0
    property real peakGpuEdge: 0
    property real peakGpuWatts: 0
    property real peakGpuPct: 0
    property real peakNvmeTemp: 0
    property real peakRamTemp: 0

    function resetPeaks() {
        peakCpuTemp = cpuTemp
        peakCpuPct = cpuPct
        peakGpuHot = gpuHot
        peakGpuEdge = gpuEdge
        peakGpuWatts = gpuWatts
        peakGpuPct = gpuPct
        peakNvmeTemp = nvmeTemp
        peakRamTemp = ramTempMax
    }

    function num(sensor) {
        if (!sensor || !sensor.enabled) return 0
        var v = Number(sensor.value)
        return isFinite(v) ? v : 0
    }

    function str(sensor) {
        return (sensor && sensor.value) ? String(sensor.value) : ""
    }

    function shortenGpuName(raw) {
        if (!raw) return "GPU"
        var m = raw.match(/(RX\s?\d{4}|RTX\s?\d{4}|GTX\s?\d{4}|Arc\s?[A-Z]\d{3}|Radeon\s?\d{3}M?)/i)
        if (m) return m[1].toUpperCase()
        var clean = raw.replace(/\[|\]/g, "").trim()
        return clean.length > 10 ? clean.slice(0, 10) : clean
    }

    function tempColor(t, warn, hot) {
        if (t <= 0) return "#94a3b8"
        if (t >= hot) return "#fb7185"
        if (t >= warn) return "#fbbf24"
        return "#34d399"
    }

    function formatGiB(bytes) {
        return (bytes / 1073741824.0).toFixed(1)
    }

    function formatStorage(bytes) {
        var tib = bytes / 1099511627776.0
        if (tib >= 1.0) return tib.toFixed(2) + " TiB"
        return (bytes / 1073741824.0).toFixed(0) + " GiB"
    }

    function formatRate(bps) {
        if (bps >= 1048576) return (bps / 1048576.0).toFixed(1) + " MB/s"
        if (bps >= 1024) return Math.round(bps / 1024.0) + " KB/s"
        return Math.round(bps) + " B/s"
    }

    function formatUptime(sec) {
        var s = Math.max(0, Math.floor(sec))
        var d = Math.floor(s / 86400)
        var h = Math.floor((s % 86400) / 3600)
        var m = Math.floor((s % 3600) / 60)
        if (d > 0) return d + "d " + h + "h"
        if (h > 0) return h + "h " + m + "m"
        return m + "m"
    }

    // --- Native KDE Plasma 6 Sensors (ksystemstats) ---
    Sensors.Sensor { id: sCpuUsage; sensorId: "cpu/all/usage"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sCpuTemp; sensorId: root.idCpuTemp; enabled: root.idCpuTemp.length > 0; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sCpuFreq; sensorId: "cpu/all/averageFrequency"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sCpuThreads; sensorId: "cpu/all/coreCount"; updateRateLimit: 60000 }

    Sensors.Sensor { id: sGpuName; sensorId: root.idGpuPrefix + "/name"; updateRateLimit: 60000 }
    Sensors.Sensor { id: sGpuUsage; sensorId: root.idGpuPrefix + "/usage"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuEdge; sensorId: root.idGpuPrefix + "/temperature"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuHot; sensorId: root.idGpuHotspot; enabled: root.idGpuHotspot.length > 0; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuMemT; sensorId: root.idGpuMemTemp; enabled: root.idGpuMemTemp.length > 0; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuPower1; sensorId: root.idGpuPrefix + "/power1"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuPower; sensorId: root.idGpuPrefix + "/power"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuCoreFreq; sensorId: root.idGpuPrefix + "/coreFrequency"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuMemFreq; sensorId: root.idGpuPrefix + "/memoryFrequency"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuVolt; sensorId: root.idGpuPrefix + "/in0"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuFan; sensorId: root.idGpuPrefix + "/fan1"; updateRateLimit: 1500 }
    Sensors.Sensor { id: sGpuVramUsed; sensorId: root.idGpuPrefix + "/usedVram"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sGpuVramTotal; sensorId: root.idGpuPrefix + "/totalVram"; updateRateLimit: 10000 }

    Sensors.Sensor { id: sRamUsed; sensorId: "memory/physical/used"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sRamTotal; sensorId: "memory/physical/total"; updateRateLimit: 10000 }
    Sensors.Sensor { id: sRamTemp1; sensorId: root.idRamTemp1; enabled: root.idRamTemp1.length > 0; updateRateLimit: 2000 }
    Sensors.Sensor { id: sRamTemp2; sensorId: root.idRamTemp2; enabled: root.idRamTemp2.length > 0; updateRateLimit: 2000 }

    Sensors.Sensor { id: sNvmeTemp; sensorId: root.idNvmeTemp; enabled: root.idNvmeTemp.length > 0; updateRateLimit: 2000 }
    Sensors.Sensor { id: sDiskUsed; sensorId: root.idDiskPrefix + "/used"; updateRateLimit: 15000 }
    Sensors.Sensor { id: sDiskTotal; sensorId: root.idDiskPrefix + "/total"; updateRateLimit: 60000 }
    Sensors.Sensor { id: sDiskRead; sensorId: "disk/all/read"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sDiskWrite; sensorId: "disk/all/write"; updateRateLimit: root.rateLimit }

    Sensors.Sensor { id: sFanPump; sensorId: root.idFanPump; enabled: root.idFanPump.length > 0; updateRateLimit: 2000 }
    Sensors.Sensor { id: sFan1; sensorId: root.idFan1; enabled: root.idFan1.length > 0; updateRateLimit: 2000 }
    Sensors.Sensor { id: sFan2; sensorId: root.idFan2; enabled: root.idFan2.length > 0; updateRateLimit: 2000 }
    Sensors.Sensor { id: sFan3; sensorId: root.idFan3; enabled: root.idFan3.length > 0; updateRateLimit: 2000 }

    Sensors.Sensor { id: sNetDown; sensorId: "network/all/download"; updateRateLimit: root.rateLimit }
    Sensors.Sensor { id: sNetUp; sensorId: "network/all/upload"; updateRateLimit: root.rateLimit }

    Sensors.Sensor { id: sOsName; sensorId: "os/system/name"; updateRateLimit: 60000 }
    Sensors.Sensor { id: sUptime; sensorId: "os/system/uptime"; updateRateLimit: 2000 }
    Sensors.Sensor { id: sKernel; sensorId: "os/kernel/version"; updateRateLimit: 60000 }

    // Computed reactive values
    readonly property string gpuDisplayName: {
        var custom = Plasmoid.configuration.gpuLabel ? String(Plasmoid.configuration.gpuLabel).trim() : ""
        if (custom.length > 0) return custom
        return shortenGpuName(str(sGpuName))
    }
    readonly property string osDisplayName: str(sOsName) || "Linux"

    readonly property real cpuPct: num(sCpuUsage)
    readonly property real cpuTemp: num(sCpuTemp)
    readonly property real cpuGhz: num(sCpuFreq) / 1000.0
    readonly property int cpuThreadCount: {
        var c = Math.round(num(sCpuThreads))
        return (c > 0 && c <= 64) ? c : 16
    }

    readonly property real gpuPct: num(sGpuUsage)
    readonly property real gpuEdge: num(sGpuEdge)
    readonly property real gpuHot: num(sGpuHot) > 0 ? num(sGpuHot) : num(sGpuEdge)
    readonly property real gpuMemT: num(sGpuMemT)
    readonly property real gpuWatts: num(sGpuPower1) > 0 ? num(sGpuPower1) : num(sGpuPower)
    readonly property real gpuCoreMhz: num(sGpuCoreFreq)
    readonly property real gpuMemMhz: num(sGpuMemFreq)
    readonly property real gpuVolt: num(sGpuVolt)
    readonly property real gpuFanRpm: num(sGpuFan)
    readonly property real vramUsed: num(sGpuVramUsed)
    readonly property real vramTotal: Math.max(1, num(sGpuVramTotal))
    readonly property real vramPct: (vramUsed / vramTotal) * 100.0

    readonly property real ramUsed: num(sRamUsed)
    readonly property real ramTotal: Math.max(1, num(sRamTotal))
    readonly property real ramPct: (ramUsed / ramTotal) * 100.0
    readonly property real ramTemp1: num(sRamTemp1)
    readonly property real ramTemp2: num(sRamTemp2)
    readonly property real ramTempMax: Math.max(ramTemp1, ramTemp2)
    readonly property bool hasRamTemp: ramTemp1 > 0 || ramTemp2 > 0

    readonly property real nvmeTemp: num(sNvmeTemp)
    readonly property real diskUsed: num(sDiskUsed)
    readonly property real diskTotal: Math.max(1, num(sDiskTotal))
    readonly property real diskPct: (diskUsed / diskTotal) * 100.0

    readonly property real fanPumpRpm: num(sFanPump)
    readonly property real fan1Rpm: num(sFan1)
    readonly property real fan2Rpm: num(sFan2)
    readonly property real fan3Rpm: num(sFan3)
    readonly property bool hasAnyCooling: (root.idFanPump.length > 0 || root.idFan1.length > 0 || root.idFan2.length > 0 || root.idFan3.length > 0)
    readonly property real fanCaseAvg: {
        var sum = 0
        var cnt = 0
        if (fan1Rpm > 0) { sum += fan1Rpm; cnt++ }
        if (fan2Rpm > 0) { sum += fan2Rpm; cnt++ }
        if (fan3Rpm > 0) { sum += fan3Rpm; cnt++ }
        return cnt > 0 ? (sum / cnt) : 0
    }
    readonly property string caseFansSummary: {
        var vals = []
        if (fan1Rpm > 0) vals.push(Math.round(fan1Rpm))
        if (fan2Rpm > 0) vals.push(Math.round(fan2Rpm))
        if (vals.length === 0 && fan3Rpm > 0) vals.push(Math.round(fan3Rpm))
        return vals.length > 0 ? vals.join(" · ") : "—"
    }

    readonly property string kernelShort: {
        var k = str(sKernel)
        if (!k) return ""
        var parts = k.split("-")
        return parts[0]
    }

    // Rolling sparkline history (48 points)
    property var cpuHist: []
    property var gpuHist: []

    Component.onCompleted: {
        var initC = []
        var initG = []
        for (var i = 0; i < 48; i++) {
            initC.push(0)
            initG.push(0)
        }
        cpuHist = initC
        gpuHist = initG
    }

    Timer {
        interval: root.rateLimit
        running: true
        repeat: true
        onTriggered: {
            var c = root.cpuHist.slice(1)
            c.push(root.cpuPct)
            root.cpuHist = c

            var g = root.gpuHist.slice(1)
            g.push(root.gpuPct)
            root.gpuHist = g

            // Update peaks
            if (root.cpuTemp > root.peakCpuTemp) root.peakCpuTemp = root.cpuTemp
            if (root.cpuPct > root.peakCpuPct) root.peakCpuPct = root.cpuPct
            if (root.gpuHot > root.peakGpuHot) root.peakGpuHot = root.gpuHot
            if (root.gpuEdge > root.peakGpuEdge) root.peakGpuEdge = root.gpuEdge
            if (root.gpuWatts > root.peakGpuWatts) root.peakGpuWatts = root.gpuWatts
            if (root.gpuPct > root.peakGpuPct) root.peakGpuPct = root.gpuPct
            if (root.nvmeTemp > root.peakNvmeTemp) root.peakNvmeTemp = root.nvmeTemp
            if (root.ramTempMax > root.peakRamTemp) root.peakRamTemp = root.ramTempMax
        }
    }

    // Compact representation if placed in a panel
    compactRepresentation: Item {
        Layout.minimumWidth: compactRow.implicitWidth + 12
        Layout.preferredWidth: compactRow.implicitWidth + 14
        Layout.fillHeight: true

        Row {
            id: compactRow
            anchors.centerIn: parent
            spacing: 10

            Row {
                spacing: 4
                Rectangle { width: 7; height: 7; radius: 3.5; color: root.cpuColor; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: Math.round(root.cpuPct) + "% · " + Math.round(root.cpuTemp) + "°"
                    color: "#f8fafc"
                    font.pixelSize: 12
                    font.family: "monospace"
                }
            }
            Row {
                spacing: 4
                Rectangle { width: 7; height: 7; radius: 3.5; color: root.gpuColor; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: Math.round(root.gpuPct) + "% · " + Math.round(root.gpuHot) + "°"
                    color: "#f8fafc"
                    font.pixelSize: 12
                    font.family: "monospace"
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    // Full desktop glassmorphism panel
    fullRepresentation: Item {
        id: fullRoot
        implicitWidth: 356
        implicitHeight: root.collapsed ? 46 : (mainCol.implicitHeight + 28)
        Layout.minimumWidth: 320
        Layout.minimumHeight: 46
        Layout.preferredWidth: 356
        Layout.preferredHeight: root.collapsed ? 46 : (mainCol.implicitHeight + 28)

        readonly property real alpha: Math.max(0, Math.min(0.95, (Plasmoid.configuration.bgOpacity ?? 72) / 100.0))
        readonly property real targetHeight: root.collapsed ? 46 : Math.min(fullRoot.height, Math.max(260, mainCol.implicitHeight + 28))

        // Floating Glass Card Container (smoothly collapses to top pill!)
        Rectangle {
            id: card
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: fullRoot.targetHeight
            radius: root.collapsed ? 14 : 18
            color: Qt.rgba(0.055, 0.062, 0.11, fullRoot.alpha)
            border.color: fullRoot.alpha > 0.05 ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
            border.width: fullRoot.alpha > 0.05 ? 1 : 0
            clip: true

            Behavior on height {
                NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
            }
            Behavior on radius {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }

            // Subtle top glass sheen gradient
            Rectangle {
                visible: fullRoot.alpha > 0.05
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.055) }
                    GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.12) }
                }
            }

            // === COLLAPSED FLOATING PILL BAR ===
            Item {
                visible: root.collapsed
                anchors.fill: parent

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 12
                    spacing: 10

                    Row {
                        spacing: 5
                        Layout.alignment: Qt.AlignVCenter
                        HwIcon { visible: root.iconsEnabled; name: "amd"; iconColor: root.cpuColor; size: 13; anchors.verticalCenter: parent.verticalCenter }
                        Rectangle { visible: !root.iconsEnabled; width: 7; height: 7; radius: 3.5; color: root.cpuColor; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: "CPU " + Math.round(root.cpuPct) + "% · " + Math.round(root.cpuTemp) + "°"
                            color: "#f8fafc"
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            font.family: "monospace"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Rectangle {
                        width: 1
                        height: 14
                        Layout.alignment: Qt.AlignVCenter
                        color: Qt.rgba(1, 1, 1, 0.14)
                    }

                    Row {
                        spacing: 5
                        Layout.alignment: Qt.AlignVCenter
                        HwIcon { visible: root.iconsEnabled; name: "gpu"; iconColor: root.gpuColor; size: 13; anchors.verticalCenter: parent.verticalCenter }
                        Rectangle { visible: !root.iconsEnabled; width: 7; height: 7; radius: 3.5; color: root.gpuColor; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: "GPU " + Math.round(root.gpuPct) + "% · " + Math.round(root.gpuHot) + "°"
                            color: "#f8fafc"
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            font.family: "monospace"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.formatGiB(root.ramUsed) + "G"
                        color: Qt.rgba(0.796, 0.835, 0.882, 0.72)
                        font.pixelSize: 11
                        font.family: "monospace"
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Rectangle {
                        width: 22
                        height: 22
                        radius: 7
                        Layout.alignment: Qt.AlignVCenter
                        color: Qt.rgba(1, 1, 1, 0.08)

                        Text {
                            anchors.centerIn: parent
                            text: "▾"
                            color: "#e2e8f0"
                            font.pixelSize: 12
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.collapsed = false
                }
            }

            // === EXPANDED FULL PANEL ===
            ColumnLayout {
                id: mainCol
                visible: !root.collapsed
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 14
                spacing: 10

                // --- Header Row (Collapse toggle + Title + Uptime + Tab Switcher) ---
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Item {
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: titleRow.implicitWidth
                        implicitHeight: Math.max(22, titleRow.implicitHeight)

                        Row {
                            id: titleRow
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 7

                            HwIcon {
                                visible: root.iconsEnabled
                                name: "cachyos"
                                iconColor: root.cpuColor
                                size: 16
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Item {
                                visible: !root.iconsEnabled
                                width: 10
                                height: 10
                                anchors.verticalCenter: parent.verticalCenter

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 14
                                    height: 14
                                    radius: 7
                                    color: Qt.rgba(root.cpuColor.r, root.cpuColor.g, root.cpuColor.b, 0.25)
                                }

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: root.cpuColor
                                }
                            }

                            Text {
                                text: Plasmoid.configuration.headerTitle || "SYSTEM"
                                color: "#f8fafc"
                                font.pixelSize: 12
                                font.weight: Font.Bold
                                font.letterSpacing: 1.2
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: "▴"
                                color: Qt.rgba(0.796, 0.835, 0.882, 0.62)
                                font.pixelSize: 11
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.collapsed = true
                        }
                    }

                    Text {
                        visible: (Plasmoid.configuration.showUptime ?? true) && root.num(sUptime) > 0
                        text: "· " + root.formatUptime(root.num(sUptime))
                        color: Qt.rgba(0.796, 0.835, 0.882, 0.55)
                        font.pixelSize: 10
                        font.family: "monospace"
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item { Layout.fillWidth: true }

                    // Segmented Tab Switcher (Übersicht | Details)
                    Rectangle {
                        radius: 8
                        color: Qt.rgba(1, 1, 1, 0.06)
                        border.color: Qt.rgba(1, 1, 1, 0.09)
                        border.width: 1
                        implicitWidth: tabRow.implicitWidth + 4
                        implicitHeight: 24

                        Row {
                            id: tabRow
                            anchors.centerIn: parent
                            spacing: 2

                            Rectangle {
                                radius: 6
                                implicitWidth: t0.implicitWidth + 14
                                implicitHeight: 20
                                color: root.activeTab === 0 ? Qt.rgba(root.cpuColor.r, root.cpuColor.g, root.cpuColor.b, 0.24) : "transparent"
                                border.color: root.activeTab === 0 ? Qt.rgba(root.cpuColor.r, root.cpuColor.g, root.cpuColor.b, 0.50) : "transparent"
                                border.width: 1

                                Text {
                                    id: t0
                                    anchors.centerIn: parent
                                    text: root.tr("tabOverview")
                                    color: root.activeTab === 0 ? "#f8fafc" : Qt.rgba(0.796, 0.835, 0.882, 0.65)
                                    font.pixelSize: 10
                                    font.weight: root.activeTab === 0 ? Font.DemiBold : Font.Normal
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.activeTab = 0
                                }
                            }

                            Rectangle {
                                radius: 6
                                implicitWidth: t1.implicitWidth + 14
                                implicitHeight: 20
                                color: root.activeTab === 1 ? Qt.rgba(root.gpuColor.r, root.gpuColor.g, root.gpuColor.b, 0.24) : "transparent"
                                border.color: root.activeTab === 1 ? Qt.rgba(root.gpuColor.r, root.gpuColor.g, root.gpuColor.b, 0.50) : "transparent"
                                border.width: 1

                                Text {
                                    id: t1
                                    anchors.centerIn: parent
                                    text: root.tr("tabDetails")
                                    color: root.activeTab === 1 ? "#f8fafc" : Qt.rgba(0.796, 0.835, 0.882, 0.65)
                                    font.pixelSize: 10
                                    font.weight: root.activeTab === 1 ? Font.DemiBold : Font.Normal
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.activeTab = 1
                                }
                            }
                        }
                    }
                }

                // ======================================================
                // TAB 0: ÜBERSICHT (Clean Hero Dashboard)
                // ======================================================
                ColumnLayout {
                    visible: root.activeTab === 0
                    Layout.fillWidth: true
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        RingGauge {
                            Layout.fillWidth: true
                            value: root.cpuPct
                            label: "CPU"
                            iconName: "amd"
                            showIcon: root.iconsEnabled
                            temperature: root.cpuTemp
                            accentColor: root.cpuColor
                            primaryDetail: root.cpuTemp > 0 ? (Math.round(root.cpuTemp) + " °C") : "—"
                            secondaryDetail: root.cpuGhz > 0.1 ? root.cpuGhz.toFixed(1) + " GHz" : ""
                            ringSize: Math.max(88, Math.min(108, Math.floor((card.width - 56) / 2)))
                        }

                        RingGauge {
                            Layout.fillWidth: true
                            value: root.gpuPct
                            label: root.gpuDisplayName
                            iconName: "gpu"
                            showIcon: root.iconsEnabled
                            temperature: root.gpuHot
                            accentColor: root.gpuColor
                            primaryDetail: root.gpuEdge > 0 ? (Math.round(root.gpuEdge) + " °C") : "—"
                            secondaryDetail: root.gpuWatts > 0.5 ? (Math.round(root.gpuWatts) + " W") : (root.gpuHot > 0 ? ("Hot " + Math.round(root.gpuHot) + "°") : "")
                            ringSize: Math.max(88, Math.min(108, Math.floor((card.width - 56) / 2)))
                        }
                    }

                    CoreEqualizer {
                        visible: Plasmoid.configuration.showCores ?? true
                        Layout.fillWidth: true
                        threadCount: root.cpuThreadCount
                        rateLimit: root.rateLimit
                        active: !root.collapsed && root.activeTab === 0 && (Plasmoid.configuration.showCores ?? true)
                        barColor: root.cpuColor
                        titleLabel: root.tr("coresTitle")
                    }

                    SparklineChart {
                        id: spark
                        visible: Plasmoid.configuration.showGraph ?? true
                        Layout.fillWidth: true
                        cpuHistory: root.cpuHist
                        gpuHistory: root.gpuHist
                        cpuColor: root.cpuColor
                        gpuColor: root.gpuColor
                        gpuName: root.gpuDisplayName
                        historyLabel: root.tr("historyTitle")

                        Connections {
                            target: root
                            function onCpuHistChanged() { spark.repaint() }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        MetricBar {
                            Layout.fillWidth: true
                            label: "RAM"
                            iconName: "ram"
                            showIcon: root.iconsEnabled
                            percent: root.ramPct
                            barColor: root.ramColor
                            valueText: root.formatGiB(root.ramUsed) + " / " + root.formatGiB(root.ramTotal) + " GiB"
                            badgeText: ((Plasmoid.configuration.showRamTemp ?? true) && root.ramTempMax > 0) ? (Math.round(root.ramTempMax) + " °C") : ""
                        }

                        MetricBar {
                            Layout.fillWidth: true
                            label: "VRAM"
                            iconName: "gpu"
                            showIcon: root.iconsEnabled
                            percent: root.vramPct
                            barColor: root.vramColor
                            valueText: root.formatGiB(root.vramUsed) + " / " + root.formatGiB(root.vramTotal) + " GiB"
                            badgeText: root.gpuMemT > 0 ? (Math.round(root.gpuMemT) + " °C") : ""
                        }

                        MetricBar {
                            visible: Plasmoid.configuration.showDisk ?? true
                            Layout.fillWidth: true
                            label: root.tr("storageLabel")
                            iconName: "nvme"
                            showIcon: root.iconsEnabled
                            percent: root.diskPct
                            barColor: root.diskColor
                            valueText: root.formatStorage(root.diskUsed) + " / " + root.formatStorage(root.diskTotal)
                            badgeText: root.nvmeTemp > 0 ? (Math.round(root.nvmeTemp) + " °C") : ""
                        }
                    }

                    GridLayout {
                        visible: Plasmoid.configuration.showSensors ?? true
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("cpuTemp")
                            iconName: "temp"
                            showIcon: root.iconsEnabled
                            valueText: root.cpuTemp > 0 ? (Math.round(root.cpuTemp) + " °C") : "—"
                            subText: root.peakCpuTemp > 0 ? ("Max " + Math.round(root.peakCpuTemp) + "°") : ""
                            dotColor: root.tempColor(root.cpuTemp, 72, 85)
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("gpuHotspot")
                            iconName: "temp"
                            showIcon: root.iconsEnabled
                            valueText: root.gpuHot > 0 ? (Math.round(root.gpuHot) + " °C") : "—"
                            subText: root.peakGpuHot > 0 ? ("Max " + Math.round(root.peakGpuHot) + "°") : ""
                            dotColor: root.tempColor(root.gpuHot, 80, 95)
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("gpuFan")
                            iconName: "fan"
                            showIcon: root.iconsEnabled
                            valueText: root.gpuFanRpm > 0 ? (Math.round(root.gpuFanRpm) + " RPM") : "Zero-RPM"
                            subText: root.gpuCoreMhz > 0 ? (Math.round(root.gpuCoreMhz) + " MHz") : ""
                            dotColor: root.gpuColor
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.hasAnyCooling ? root.tr("cooling") : root.tr("cpuClock")
                            iconName: root.hasAnyCooling ? "fan" : "bolt"
                            showIcon: root.iconsEnabled
                            valueText: {
                                if (!root.hasAnyCooling) return root.cpuGhz > 0.1 ? (root.cpuGhz.toFixed(2) + " GHz") : "—"
                                if (root.fanCaseAvg > 0) return Math.round(root.fanCaseAvg) + " RPM"
                                if (root.fanPumpRpm > 0) return Math.round(root.fanPumpRpm) + " RPM"
                                return "0 RPM"
                            }
                            subText: {
                                if (!root.hasAnyCooling) return root.cpuThreadCount + " Threads"
                                return (root.fanCaseAvg > 0 && root.fanPumpRpm > 0) ? ("P " + Math.round(root.fanPumpRpm)) : ""
                            }
                            dotColor: root.cpuColor
                        }
                    }

                    ColumnLayout {
                        visible: (Plasmoid.configuration.showNetwork ?? true) || (Plasmoid.configuration.showDiskIo ?? true)
                        Layout.fillWidth: true
                        spacing: 6

                        Rectangle {
                            visible: Plasmoid.configuration.showNetwork ?? true
                            Layout.fillWidth: true
                            height: 26
                            radius: 8
                            color: Qt.rgba(1, 1, 1, 0.035)
                            border.color: Qt.rgba(1, 1, 1, 0.06)
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 6

                                HwIcon {
                                    visible: root.iconsEnabled
                                    name: "net"
                                    iconColor: Qt.rgba(0.796, 0.835, 0.882, 0.56)
                                    size: 12
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Text {
                                    text: root.tr("netLabel")
                                    color: Qt.rgba(0.796, 0.835, 0.882, 0.48)
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.8
                                }

                                Item { Layout.fillWidth: true }

                                Text {
                                    text: "↓ " + root.formatRate(root.num(sNetDown))
                                    color: root.ramColor
                                    font.pixelSize: 11
                                    font.family: "monospace"
                                }

                                Text {
                                    text: "·"
                                    color: Qt.rgba(0.796, 0.835, 0.882, 0.35)
                                    font.pixelSize: 11
                                }

                                Text {
                                    text: "↑ " + root.formatRate(root.num(sNetUp))
                                    color: root.cpuColor
                                    font.pixelSize: 11
                                    font.family: "monospace"
                                }
                            }
                        }

                        Rectangle {
                            visible: Plasmoid.configuration.showDiskIo ?? true
                            Layout.fillWidth: true
                            height: 26
                            radius: 8
                            color: Qt.rgba(1, 1, 1, 0.035)
                            border.color: Qt.rgba(1, 1, 1, 0.06)
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 6

                                HwIcon {
                                    visible: root.iconsEnabled
                                    name: "disk"
                                    iconColor: Qt.rgba(0.796, 0.835, 0.882, 0.56)
                                    size: 12
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Text {
                                    text: root.tr("diskIoLabel")
                                    color: Qt.rgba(0.796, 0.835, 0.882, 0.48)
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 0.8
                                }

                                Item { Layout.fillWidth: true }

                                Text {
                                    text: "R " + root.formatRate(root.num(sDiskRead))
                                    color: root.diskColor
                                    font.pixelSize: 11
                                    font.family: "monospace"
                                }

                                Text {
                                    text: "·"
                                    color: Qt.rgba(0.796, 0.835, 0.882, 0.35)
                                    font.pixelSize: 11
                                }

                                Text {
                                    text: "W " + root.formatRate(root.num(sDiskWrite))
                                    color: root.vramColor
                                    font.pixelSize: 11
                                    font.family: "monospace"
                                }
                            }
                        }
                    }
                }

                // ======================================================
                // TAB 1: DETAILS (Peaks, GPU Telemetry, Fans, System)
                // ======================================================
                ColumnLayout {
                    visible: root.activeTab === 1
                    Layout.fillWidth: true
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: root.tr("sessionPeaks")
                            color: Qt.rgba(0.796, 0.835, 0.882, 0.56)
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                            font.letterSpacing: 0.8
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            radius: 6
                            color: Qt.rgba(1, 1, 1, 0.07)
                            border.color: Qt.rgba(1, 1, 1, 0.12)
                            border.width: 1
                            implicitWidth: resetLbl.implicitWidth + 14
                            implicitHeight: 20

                            Text {
                                id: resetLbl
                                anchors.centerIn: parent
                                text: "↺ Reset"
                                color: "#e2e8f0"
                                font.pixelSize: 10
                                font.weight: Font.Medium
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.resetPeaks()
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8

                        SensorTile {
                            Layout.fillWidth: true
                            label: "CPU Peak"
                            iconName: "peak"
                            showIcon: root.iconsEnabled
                            valueText: root.peakCpuTemp > 0 ? (Math.round(root.peakCpuTemp) + " °C") : "—"
                            subText: Math.round(root.peakCpuPct) + "% " + root.tr("loadShort")
                            dotColor: root.tempColor(root.peakCpuTemp, 72, 85)
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: "GPU Hot Peak"
                            iconName: "peak"
                            showIcon: root.iconsEnabled
                            valueText: root.peakGpuHot > 0 ? (Math.round(root.peakGpuHot) + " °C") : "—"
                            subText: root.peakGpuEdge > 0 ? (Math.round(root.peakGpuEdge) + "° Edge") : ""
                            dotColor: root.tempColor(root.peakGpuHot, 80, 95)
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: "GPU Power Peak"
                            iconName: "bolt"
                            showIcon: root.iconsEnabled
                            valueText: root.peakGpuWatts > 0 ? (Math.round(root.peakGpuWatts) + " W") : "—"
                            subText: Math.round(root.peakGpuPct) + "% " + root.tr("loadShort")
                            dotColor: root.gpuColor
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.peakNvmeTemp > 0 ? "NVMe / RAM Peak" : "RAM Peak"
                            iconName: "nvme"
                            showIcon: root.iconsEnabled
                            valueText: root.peakNvmeTemp > 0 ? (Math.round(root.peakNvmeTemp) + " °C") : (root.peakRamTemp > 0 ? (Math.round(root.peakRamTemp) + " °C") : "—")
                            subText: (root.peakNvmeTemp > 0 && root.peakRamTemp > 0) ? ("RAM " + Math.round(root.peakRamTemp) + "°") : ""
                            dotColor: root.diskColor
                        }
                    }

                    Text {
                        text: root.gpuDisplayName + " " + root.tr("telemetrySuffix")
                        color: Qt.rgba(0.796, 0.835, 0.882, 0.56)
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.8
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("gpuVramClock")
                            iconName: "gpu"
                            showIcon: root.iconsEnabled
                            valueText: root.gpuCoreMhz > 0 ? (Math.round(root.gpuCoreMhz) + " MHz") : "—"
                            subText: root.gpuMemMhz > 0 ? ("Mem " + Math.round(root.gpuMemMhz)) : ""
                            dotColor: root.gpuColor
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("voltagePower")
                            iconName: "bolt"
                            showIcon: root.iconsEnabled
                            valueText: root.gpuVolt > 0 ? (root.gpuVolt.toFixed(2) + " V") : (root.gpuWatts > 0 ? (Math.round(root.gpuWatts) + " W") : "—")
                            subText: (root.gpuVolt > 0 && root.gpuWatts > 0) ? (Math.round(root.gpuWatts) + " W") : ""
                            dotColor: root.vramColor
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("gpuSensors")
                            iconName: "temp"
                            showIcon: root.iconsEnabled
                            valueText: root.gpuEdge > 0 ? (Math.round(root.gpuEdge) + "° / " + Math.round(root.gpuHot) + "°") : "—"
                            subText: root.gpuMemT > 0 ? ("Mem " + Math.round(root.gpuMemT) + "°") : ""
                            dotColor: root.tempColor(root.gpuHot, 80, 95)
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("gpuFan")
                            iconName: "fan"
                            showIcon: root.iconsEnabled
                            valueText: root.gpuFanRpm > 0 ? (Math.round(root.gpuFanRpm) + " RPM") : "Zero-RPM"
                            subText: root.gpuFanRpm > 0 ? root.tr("active") : root.tr("silent")
                            dotColor: root.ramColor
                        }
                    }

                    Text {
                        text: root.tr("fansThermals")
                        color: Qt.rgba(0.796, 0.835, 0.882, 0.56)
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.8
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8

                        SensorTile {
                            visible: root.idFanPump.length > 0
                            Layout.fillWidth: true
                            label: root.tr("aioPump")
                            iconName: "fan"
                            showIcon: root.iconsEnabled
                            valueText: root.fanPumpRpm > 0 ? (Math.round(root.fanPumpRpm) + " RPM") : "—"
                            subText: root.fanPumpRpm > 0 ? root.tr("active") : ""
                            dotColor: root.cpuColor
                        }

                        SensorTile {
                            visible: root.idFan1.length > 0 || root.idFan2.length > 0 || root.idFan3.length > 0
                            Layout.fillWidth: true
                            label: root.tr("caseFans")
                            iconName: "fan"
                            showIcon: root.iconsEnabled
                            valueText: root.caseFansSummary
                            subText: (root.fan1Rpm > 0 && root.fan2Rpm > 0 && root.fan3Rpm > 0) ? ("#3 " + Math.round(root.fan3Rpm)) : "RPM"
                            dotColor: root.ramColor
                        }

                        SensorTile {
                            visible: root.hasRamTemp
                            Layout.fillWidth: true
                            label: "RAM Temp"
                            iconName: "ram"
                            showIcon: root.iconsEnabled
                            valueText: (root.ramTemp1 > 0 && root.ramTemp2 > 0)
                                ? (Math.round(root.ramTemp1) + "° / " + Math.round(root.ramTemp2) + "°")
                                : (Math.round(root.ramTempMax) + " °C")
                            subText: "DIMM"
                            dotColor: root.tempColor(root.ramTempMax, 48, 55)
                        }

                        SensorTile {
                            Layout.fillWidth: true
                            label: root.tr("nvmeStorage")
                            iconName: "nvme"
                            showIcon: root.iconsEnabled
                            valueText: root.nvmeTemp > 0 ? (Math.round(root.nvmeTemp) + " °C") : root.formatStorage(root.diskUsed)
                            subText: root.nvmeTemp > 0 ? (root.formatStorage(root.diskUsed) + " " + root.tr("usedShort")) : (root.tr("ofWord") + " " + root.formatStorage(root.diskTotal))
                            dotColor: root.nvmeTemp > 0 ? root.tempColor(root.nvmeTemp, 60, 72) : root.diskColor
                        }
                    }

                    // --- System Info Footer ---
                    Rectangle {
                        Layout.fillWidth: true
                        height: 28
                        radius: 8
                        color: Qt.rgba(1, 1, 1, 0.035)
                        border.color: Qt.rgba(1, 1, 1, 0.06)
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 6

                            Text {
                                text: root.osDisplayName + (root.kernelShort ? (" · " + root.kernelShort) : "")
                                color: Qt.rgba(0.886, 0.910, 0.941, 0.78)
                                font.pixelSize: 11
                                font.weight: Font.Medium
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: "up " + root.formatUptime(root.num(sUptime))
                                color: Qt.rgba(0.796, 0.835, 0.882, 0.65)
                                font.pixelSize: 11
                                font.family: "monospace"
                            }
                        }
                    }
                }
            }
        }
    }
}

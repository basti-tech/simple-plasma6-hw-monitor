.pragma library

function isGerman(langMode) {
    // 0 = Auto (system locale), 1 = English, 2 = Deutsch
    if (langMode === 1) return false;
    if (langMode === 2) return true;
    try {
        var loc = Qt.locale().name || "";
        return loc.toLowerCase().indexOf("de") === 0;
    } catch (e) {
        return false;
    }
}

var dict = {
    // Tabs & Headers
    tabOverview:       { de: "Übersicht",              en: "Overview" },
    tabDetails:        { de: "Details",                en: "Details" },
    coresTitle:        { de: "CPU KERNE",              en: "CPU CORES" },
    historyTitle:      { de: "VERLAUF",                en: "HISTORY" },
    storageLabel:      { de: "Speicher",               en: "Storage" },
    cpuTemp:           { de: "CPU Temp",               en: "CPU Temp" },
    gpuHotspot:        { de: "GPU Hotspot",            en: "GPU Hotspot" },
    gpuFan:            { de: "GPU Lüfter",             en: "GPU Fan" },
    cooling:           { de: "Kühlung",                en: "Cooling" },
    cpuClock:          { de: "CPU Takt",               en: "CPU Clock" },
    netLabel:          { de: "NETZ",                   en: "NET" },
    diskIoLabel:       { de: "DISK I/O",               en: "DISK I/O" },

    // Details Tab
    sessionPeaks:      { de: "SPITZENWERTE (SESSION)", en: "SESSION PEAKS" },
    loadShort:         { de: "Last",                   en: "Load" },
    telemetrySuffix:   { de: "TELEMETRIE",             en: "TELEMETRY" },
    gpuVramClock:      { de: "GPU / VRAM Takt",        en: "GPU / VRAM Clock" },
    voltagePower:      { de: "Spannung & Watt",        en: "Voltage & Power" },
    gpuSensors:        { de: "GPU Sensoren",           en: "GPU Sensors" },
    active:            { de: "Aktiv",                  en: "Active" },
    silent:            { de: "Lautlos",                en: "Silent" },
    fansThermals:      { de: "LÜFTER & TEMPERATUREN",  en: "FANS & THERMALS" },
    aioPump:           { de: "AIO Pumpe",              en: "AIO Pump" },
    caseFans:          { de: "Gehäuselüfter",          en: "Case Fans" },
    nvmeStorage:       { de: "NVMe / Speicher",        en: "NVMe / Storage" },
    usedShort:         { de: "bel.",                   en: "used" },
    ofWord:            { de: "von",                    en: "of" },

    // Config: General
    cfgLanguage:       { de: "Sprache:",               en: "Language:" },
    cfgLangAuto:       { de: "Automatisch (System)",   en: "Auto (System)" },
    cfgTitle:          { de: "Überschrift:",           en: "Header Title:" },
    cfgGpuName:        { de: "GPU-Name:",              en: "GPU Name:" },
    cfgGpuPh:          { de: "Auto (z. B. RX 7900)",   en: "Auto (e.g. RX 7900)" },
    cfgTheme:          { de: "Farbschema:",            en: "Color Theme:" },
    cfgTheme0:         { de: "Aurora (Cyan & Violett)", en: "Aurora (Cyan & Violet)" },
    cfgTheme1:         { de: "Cyber (Pink & Cyan)",    en: "Cyber (Pink & Cyan)" },
    cfgTheme2:         { de: "Smaragd (Grün & Gold)",  en: "Emerald (Green & Amber)" },
    cfgTheme3:         { de: "Ice (Eisblau & Weiß)",   en: "Ice (Ice Blue & White)" },
    cfgOpacity:        { de: "Hintergrund-Deckkraft:", en: "Background Opacity:" },
    cfgInterval:       { de: "Aktualisierung:",        en: "Refresh Rate:" },
    cfgRateFast:       { de: "0,5 s (Schnell)",        en: "0.5 s (Fast)" },
    cfgRateStd:        { de: "1,0 s (Standard)",       en: "1.0 s (Default)" },
    cfgRateEco:        { de: "2,0 s (Sparsam)",        en: "2.0 s (Low Power)" },
    cfgVisibleSec:     { de: "Sichtbare Bereiche (Übersicht)", en: "Visible Sections (Overview)" },
    cfgShowIcons:      { de: "Dezente Hardware-Icons (Monochrom)", en: "Subtle monochrome hardware icons" },
    cfgShowUptime:     { de: "Uptime im Header anzeigen", en: "Show uptime in header" },
    cfgShowCores:      { de: "Per-Core CPU-Equalizer", en: "Per-core CPU equalizer" },
    cfgShowGraph:      { de: "Live-Verlaufsgraph (CPU & GPU)", en: "Live history chart (CPU & GPU)" },
    cfgShowDisk:       { de: "Speicherplatz-Balken",   en: "Storage usage bar" },
    cfgShowSensors:    { de: "Temperatur- & Lüfter-Kacheln (inkl. Max)", en: "Thermal & fan tiles (with peaks)" },
    cfgShowRamTemp:    { de: "RAM-Temperatur anzeigen", en: "Show RAM temperature" },
    cfgShowNet:        { de: "Netzwerk-Geschwindigkeit (Unten)", en: "Network speed footer" },
    cfgShowDiskIo:     { de: "Disk Read / Write (Unten)", en: "Disk read / write footer" },

    // Config: Sensors
    cfgSensorsHint:    {
        de: "Leere Felder nutzen automatisch die erkannten Standardwerte. Alle verfügbaren Sensor-IDs deines PCs findest du im Terminal mit: kstatsviewer --list",
        en: "Leave fields empty to use auto-detected defaults. List all available sensor IDs on your machine with: kstatsviewer --list"
    },
    cfgSecCpuGpu:      { de: "CPU & GPU",              en: "CPU & GPU" },
    cfgCpuTemp:        { de: "CPU-Temperatur:",        en: "CPU Temperature:" },
    cfgGpuPrefix:      { de: "GPU-Gerät (Prefix):",    en: "GPU Device (Prefix):" },
    cfgGpuHot:         { de: "GPU-Hotspot (optional):", en: "GPU Hotspot (optional):" },
    cfgGpuMemT:        { de: "GPU-VRAM-Temp (optional):", en: "GPU VRAM Temp (optional):" },
    cfgSecStorage:     { de: "Speicher & NVMe",        en: "Storage & NVMe" },
    cfgDiskPrefix:     { de: "Datenträger (Prefix):",  en: "Disk Device (Prefix):" },
    cfgNvmeTemp:       { de: "NVMe-Temperatur:",       en: "NVMe Temperature:" },
    cfgRam1Temp:       { de: "RAM DIMM 1 Temp:",       en: "RAM DIMM 1 Temp:" },
    cfgRam2Temp:       { de: "RAM DIMM 2 Temp:",       en: "RAM DIMM 2 Temp:" },
    cfgSecCooling:     { de: "Lüfter & Pumpe (optional)", en: "Fans & Pump (optional)" },
    cfgPump:           { de: "AIO-Pumpe:",             en: "AIO Pump:" },
    cfgFan1:           { de: "Gehäuselüfter 1:",       en: "Case Fan 1:" },
    cfgFan2:           { de: "Gehäuselüfter 2:",       en: "Case Fan 2:" },
    cfgFan3:           { de: "Gehäuselüfter 3:",       en: "Case Fan 3:" },
    cfgEgPrefix:       { de: "z. B.",                  en: "e.g." }
};

function tr(key, langMode) {
    var entry = dict[key];
    if (!entry) return key;
    return isGerman(langMode) ? entry.de : entry.en;
}

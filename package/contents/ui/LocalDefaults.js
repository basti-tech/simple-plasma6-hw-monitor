.pragma library

// Generic fallback defaults for any KDE Plasma 6 system.
// Override in Widget Settings -> "Sensoren" or run ./install.sh --auto-detect
// to auto-populate hardware-specific sensors without modifying tracked repo files.

var cpuTempSensor = "cpu/all/maximumTemperature";
var gpuPrefix = "gpu/gpu0";
var gpuHotspotSensor = "";
var gpuMemTempSensor = "";
var diskPrefix = "disk/all";
var nvmeTempSensor = "";
var ramTemp1Sensor = "";
var ramTemp2Sensor = "";
var fanPumpSensor = "";
var fan1Sensor = "";
var fan2Sensor = "";
var fan3Sensor = "";

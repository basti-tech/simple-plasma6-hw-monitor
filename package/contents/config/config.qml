import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    readonly property bool isDe: (Qt.locale().name || "").toLowerCase().indexOf("de") === 0

    ConfigCategory {
        name: isDe ? "Design & Anzeige" : "Appearance"
        icon: "preferences-desktop-color"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: isDe ? "Sensoren" : "Sensors"
        icon: "ksysguardd"
        source: "configSensors.qml"
    }
}

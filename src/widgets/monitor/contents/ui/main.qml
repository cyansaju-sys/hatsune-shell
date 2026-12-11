import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root

    // Mismos colores que los demás widgets: fondo negro y acento del esquema
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.View

    // Panel Colorizer cambia el color de texto del tema de la raíz al desplegar el widget,
    // y llegaba al popup. Los colores se leen de este elemento, que no toca
    Item {
        id: scheme
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.View
    }

    readonly property color bg: scheme.Kirigami.Theme.backgroundColor
    readonly property color fg: scheme.Kirigami.Theme.textColor
    readonly property color accent: scheme.Kirigami.Theme.highlightColor
    // Texto sobre el acento. Casi negro: con #000000 puro Kirigami.Icon podría no teñirlos
    readonly property color accentText: "#050505"
    readonly property color alert: scheme.Kirigami.Theme.negativeTextColor
    readonly property color card: mix(fg, 0.08)
    readonly property color raised: mix(fg, 0.17)
    readonly property color dim: mix(fg, 0.65)
    readonly property color selected: mix(accent, 0.28)

    function mix(color, amount) {
        return Qt.tint(bg, Qt.alpha(color, amount));
    }

    // Con el pin puesto el popup no se cierra al perder el foco
    property bool pinned: false
    hideOnWindowDeactivate: !pinned

    // Lo que se ve en el panel; el resto de sensores solo se lee con el popup abierto
    readonly property real memUsed: Number(memUsedSensor.value) || 0
    readonly property real memTotal: Number(memTotalSensor.value) || 0
    readonly property real gpuUsage: Number(gpuSensor.value) || 0

    function gib(bytes) {
        return (bytes / 1073741824).toFixed(1);
    }

    Sensors.Sensor {
        id: memUsedSensor
        sensorId: "memory/physical/used"
        updateRateLimit: 2000
    }
    Sensors.Sensor {
        id: memTotalSensor
        sensorId: "memory/physical/total"
    }
    Sensors.Sensor {
        id: gpuSensor
        sensorId: "gpu/all/usage"
        updateRateLimit: 2000
    }

    preferredRepresentation: compactRepresentation
    toolTipMainText: "Monitor del sistema"
    toolTipSubText: "Memoria " + gib(memUsed) + " de " + gib(memTotal) + " GiB · GPU " + Math.round(gpuUsage) + "%"

    compactRepresentation: Compact {}
    fullRepresentation: Panel {}
}

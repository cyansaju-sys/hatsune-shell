import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils

PlasmoidItem {
    id: root

    // Mismos colores que los demás widgets: fondo negro y acento del esquema
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.View

    readonly property color bg: Kirigami.Theme.backgroundColor
    readonly property color fg: Kirigami.Theme.textColor
    readonly property color accent: Kirigami.Theme.highlightColor
    // Texto sobre el acento. Casi negro: con #000000 puro Kirigami.Icon podría no teñirlos
    readonly property color accentText: "#050505"
    readonly property color card: mix(fg, 0.08)
    readonly property color raised: mix(fg, 0.17)
    readonly property color dim: mix(fg, 0.65)
    readonly property color selected: mix(accent, 0.28)

    function mix(color, amount) {
        return Qt.tint(bg, Qt.alpha(color, amount));
    }

    // Hora actual, para el reloj del panel y el día de hoy
    property date now: new Date()

    // Con el pin puesto el calendario no se cierra al perder el foco
    property bool pinned: false
    hideOnWindowDeactivate: !pinned

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.now = new Date()
    }

    function openDateSettings() {
        KCMUtils.KCMLauncher.openSystemSettings("kcm_clock");
        expanded = false;
    }

    preferredRepresentation: compactRepresentation
    toolTipMainText: Qt.locale().toString(now, "dddd")
    toolTipSubText: Qt.locale().toString(now, "d 'de' MMMM 'de' yyyy")

    compactRepresentation: Compact {}
    fullRepresentation: Panel {}
}

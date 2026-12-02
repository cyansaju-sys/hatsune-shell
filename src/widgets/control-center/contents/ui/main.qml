import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import org.kde.kcmutils as KCMUtils

PlasmoidItem {
    id: root

    // Colores del panel: fondo negro sólido (como Panel Colorizer) y el resto del esquema de
    // color activo, así el acento cambia con él. Todas las mezclas dan colores opacos.
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.View

    readonly property color bg: "#000000"
    readonly property color fg: Kirigami.Theme.textColor
    readonly property color accent: Kirigami.Theme.highlightColor
    // Iconos sobre el acento. Casi negro: con #000000 puro Kirigami.Icon podría no teñirlos
    readonly property color accentText: "#050505"
    readonly property color alert: Kirigami.Theme.negativeTextColor
    readonly property color card: mix(fg, 0.08)
    readonly property color raised: mix(fg, 0.17)
    readonly property color dim: mix(fg, 0.65)
    readonly property color selected: mix(accent, 0.28)

    function mix(color, amount) {
        return Qt.tint(bg, Qt.alpha(color, amount));
    }

    // Configuración guardada del widget (apps de los accesos)
    readonly property var settings: Plasmoid.configuration

    // Grosor del panel que contiene el widget; lo informa Compact.qml
    property int panelThickness: 36

    // Vista abierta: home, notifications, clipboard, wifi, bluetooth, audio, nightlight, shortcuts
    property string view: "home"

    preferredRepresentation: compactRepresentation
    toolTipMainText: "Centro de control"
    toolTipSubText: ""

    compactRepresentation: Compact {}
    fullRepresentation: Panel {}

    // Atajo global del widget (Meta+V): abre el historial del portapapeles
    Plasmoid.onActivated: view = "clipboard"

    onExpandedChanged: if (!root.expanded) view = "home"

    function run(command) {
        // El motor "executable" ignora una fuente ya conectada: el comentario la hace única
        executable.connectSource(command + " # " + Date.now());
    }

    function launch(command) {
        run(command);
        expanded = false;
    }

    function openKcm(name) {
        KCMUtils.KCMLauncher.openSystemSettings(name);
        expanded = false;
    }

    function openUrl(url) {
        Qt.openUrlExternally(url);
        expanded = false;
    }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }
}

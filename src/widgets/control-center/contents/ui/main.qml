import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.plasma5support as P5Support
import org.kde.kcmutils as KCMUtils

PlasmoidItem {
    id: root

    // Colores del panel: fondo negro sólido (como Panel Colorizer) y el resto del esquema de
    // color activo, así el acento cambia con él. Todas las mezclas dan colores opacos.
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
    // Iconos sobre el acento. Casi negro: con #000000 puro Kirigami.Icon podría no teñirlos
    readonly property color accentText: "#050505"
    readonly property color alert: scheme.Kirigami.Theme.negativeTextColor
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

    // Vista abierta: home, notifications, wifi, bluetooth, audio, nightlight, shortcuts
    property string view: "home"

    preferredRepresentation: compactRepresentation
    // Meta+V abre el diálogo del portapapeles, no el panel. Plasma despliega el panel igualmente
    // al pulsar el atajo: mientras dura esta marca se vuelve a plegar
    activationTogglesExpanded: false
    Plasmoid.onActivated: {
        shortcutUsed.restart();
        showClipboard();
    }
    Timer {
        id: shortcutUsed
        interval: 300
    }

    function showClipboard() {
        expanded = false;
        clipboardDialog.item?.toggle();
    }

    Loader {
        id: clipboardDialog
        source: "services/ClipboardDialog.qml"
    }
    toolTipMainText: "Centro de control"
    toolTipSubText: ""

    compactRepresentation: Compact {}
    fullRepresentation: Panel {}

    onExpandedChanged: {
        if (!root.expanded) {
            view = "home";
        } else if (shortcutUsed.running) {
            root.expanded = false;
        }
    }

    // Portapapeles y avisos propios, para no depender de la bandeja. Cada uno se carga aparte:
    // si Plasma cambia por dentro, solo falla esa parte.
    Loader {
        source: "services/Clipboard.qml"
    }
    Loader {
        source: "services/NotificationPopups.qml"
    }
    // Historial guardado; lo usan la vista de notificaciones y las emergentes
    readonly property var store: storeLoader.item
    Loader {
        id: storeLoader
        source: "services/NotificationStore.qml"
    }

    // La informa HideTray. Con bandeja, los avisos y "No molestar" los lleva Plasma
    property bool trayPresent: false

    function toggleDnd() {
        if (trayPresent) {
            run("qdbus6 org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut 'toggle do not disturb'");
        } else {
            NotificationManager.Server.inhibited = !NotificationManager.Server.inhibited;
        }
    }

    // Selector de color de KWin. Copia por el portapapeles de Qt (sin bandeja no existe la
    // interfaz D-Bus de Klipper) y avisa con el código
    function pickColor() {
        expanded = false;
        picker.connectSource("sh -c 'sleep 0.4; qdbus6 --literal org.kde.KWin /ColorPicker org.kde.kwin.ColorPicker.pick' # " + Date.now());
    }

    P5Support.DataSource {
        id: picker
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            const numbers = String(data.stdout).match(/\d+/g);
            if (data["exit code"] !== 0 || !numbers) {
                return;
            }
            const rgb = Number(numbers[numbers.length - 1]) & 0xffffff;
            const hex = "#" + rgb.toString(16).padStart(6, "0").toUpperCase();
            clipboardHelper.text = hex;
            clipboardHelper.selectAll();
            clipboardHelper.copy();
            root.run("busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications "
                + "org.freedesktop.Notifications Notify 'susssasa{sv}i' Hatsune 0 color-picker 'Color elegido' '" + hex + "' 0 0 8000");
        }
    }

    TextEdit {
        id: clipboardHelper
        visible: false
    }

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

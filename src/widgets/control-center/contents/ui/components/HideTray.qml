import QtQuick
import org.kde.plasma.plasmoid

// Oculta la bandeja del sistema del mismo panel, porque sus apps ya salen en este widget.
// Sigue cargada: de ella dependen las notificaciones y el portapapeles. En el modo de
// edición del panel vuelve a verse.
Item {
    id: hider

    // Elemento de este widget desde el que buscar el panel
    required property Item origin
    property var tray: null
    property int attempts: 0

    function find() {
        let container = origin;
        while (container && !container.isAppletContainer) {
            container = container.parent;
        }
        const siblings = container?.parent?.children ?? [];
        for (let i = 0; i < siblings.length; ++i) {
            if (siblings[i].applet?.plasmoid?.pluginName === "org.kde.plasma.systemtray") {
                tray = siblings[i];
                return;
            }
        }
    }

    // El panel crea los widgets poco a poco al arrancar
    Timer {
        interval: 1000
        repeat: true
        running: hider.tray === null && hider.attempts < 30
        onTriggered: {
            hider.attempts++;
            hider.find();
        }
    }

    Binding {
        target: hider.tray
        when: hider.tray !== null && !Plasmoid.containment.corona?.editMode
        property: "visible"
        value: false
    }
}

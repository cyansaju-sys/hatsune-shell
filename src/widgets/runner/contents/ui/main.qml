import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.workspace.dbus as DBus

PlasmoidItem {
    id: root

    property var allApps: null
    readonly property var results: runnerModel.count > 0 ? runnerModel.modelForRow(0) : null
    property alias query: runnerModel.query

    // No pinta nada en el panel: solo está ahí para recibir el atajo global
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        Layout.minimumWidth: 0
        Layout.maximumWidth: 0
    }
    Plasmoid.status: PlasmaCore.Types.HiddenStatus

    Plasmoid.onActivated: launcher.toggle()

    Launcher {
        id: launcher
    }

    // Lo que reenvía contents/code/keys.py al escribir con el escritorio vacío
    DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: "org.kde.krunner"
        path: "/App"
        iface: "hatsune.runner.Keys"

        function dbusTyped(term) {
            launcher.type(String(term));
        }
    }

    // Con el atajo del widget puesto, le suma los demás de KRunner: Alt+F2 y la tecla Buscar.
    // Plasma solo guarda uno por widget y lo repone en cada arranque, así que se repite al cargar
    Timer {
        interval: 3000
        running: String(Plasmoid.globalShortcut) !== ""
        onTriggered: {
            const action = "'activate widget " + Plasmoid.id + "'";
            executable.connectSource("busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel "
                + "setForeignShortcutKeys 'asa(ai)' 4 plasmashell " + action + " plasmashell " + action
                // Alt+Espacio, Alt+F2 y Buscar
                + " 3 4 134217760 0 0 0 4 150994993 0 0 0 4 16777362 0 0 0");
        }
    }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }

    Kicker.RootModel {
        id: rootModel
        appletInterface: root
        appNameFormat: 0
        flat: true
        sorted: true
        showSeparators: false
        // Sin recientes, la fila 0 es "Todas las aplicaciones"
        showAllApps: true
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false

        onRefreshed: root.allApps = modelForRow(0)
        Component.onCompleted: refresh()
    }

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: root
        mergeResults: true
    }
}

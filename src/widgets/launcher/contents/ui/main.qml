import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: root

    // Los mismos colores que el centro de control: negro como el panel y el acento del esquema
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
    readonly property color accentText: "#050505"
    readonly property color alert: scheme.Kirigami.Theme.negativeTextColor
    readonly property color card: mix(fg, 0.08)
    readonly property color raised: mix(fg, 0.17)
    readonly property color dim: mix(fg, 0.65)
    readonly property color selected: mix(accent, 0.28)

    function mix(color, amount) {
        return Qt.tint(bg, Qt.alpha(color, amount));
    }

    readonly property var favorites: rootModel.favoritesModel
    property var allApps: null
    readonly property var results: runnerModel.count > 0 ? runnerModel.modelForRow(0) : null
    property alias query: runnerModel.query

    preferredRepresentation: compactRepresentation
    toolTipMainText: "Aplicaciones"
    toolTipSubText: ""

    compactRepresentation: Compact {}
    fullRepresentation: Panel {}

    onExpandedChanged: if (!root.expanded) query = ""

    // Menú de clic derecho sobre el icono del panel
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: "Editar aplicaciones…"
            icon.name: "kmenuedit"
            onTriggered: processRunner.runMenuEditor()
        }
    ]

    Kicker.ProcessRunner {
        id: processRunner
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
        Component.onCompleted: {
            favoritesModel.initForClient("org.kde.plasma.kicker.favorites.instance-" + Plasmoid.id);
            refresh();
        }
    }

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: root
        favoritesModel: rootModel.favoritesModel
        mergeResults: true
    }
}

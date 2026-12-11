import QtQuick
import QtQml.Models
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root

    // Mismos colores que el centro de control y el lanzador: fondo negro y acento del esquema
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
    readonly property color card: mix(fg, 0.08)
    readonly property color raised: mix(fg, 0.17)
    readonly property color dim: mix(fg, 0.65)
    readonly property color selected: mix(accent, 0.28)

    function mix(color, amount) {
        return Qt.tint(bg, Qt.alpha(color, amount));
    }

    // Lo que está sonando (Spotify, navegador…), a través de MPRIS
    readonly property alias players: mpris
    // El reproductor elegido por Plasma; si no tiene canción (Chrome deja uno vacío que ocultaba
    // el widget con Spotify sonando), el que esté sonando o, si no, cualquiera con canción
    readonly property var player: {
        const chosen = mpris.currentPlayer;
        if ((chosen?.track ?? "") !== "") {
            return chosen;
        }
        let paused = null;
        for (let i = 0; i < sources.count; ++i) {
            const source = sources.objectAt(i)?.source;
            if ((source?.track ?? "") === "") {
                continue;
            }
            if (source.playbackStatus === Mpris.PlaybackStatus.Playing) {
                return source;
            }
            paused = paused ?? source;
        }
        return paused ?? chosen;
    }
    readonly property bool available: (player?.track ?? "") !== ""
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing

    // Con la letra abierta se refresca más a menudo
    property bool lyricsOpen: false

    // La posición no se notifica sola: se pide mientras suena (barra de progreso y letra)
    Timer {
        interval: root.expanded && root.lyricsOpen ? 500 : 1000
        repeat: true
        triggeredOnStart: true
        running: root.playing
        onTriggered: root.player?.updatePosition()
    }

    preferredRepresentation: compactRepresentation
    // Sin nada que mostrar, el panel oculta el widget (en modo de edición sigue visible)
    Plasmoid.status: available ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    onAvailableChanged: if (!available) expanded = false
    toolTipMainText: available ? player.track : "Reproductor"
    toolTipSubText: available ? (player.artist ?? "") : ""

    compactRepresentation: Compact {}
    fullRepresentation: Panel {}

    Mpris.Mpris2Model {
        id: mpris
    }
    Instantiator {
        id: sources
        model: mpris
        delegate: QtObject {
            required property var model
            readonly property var source: model.container
        }
    }
}

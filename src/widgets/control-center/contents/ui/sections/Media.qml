import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "../components"

// Lo que está sonando (Spotify, navegador, reproductores…), a través de MPRIS
Card {
    id: card

    readonly property var player: mpris.currentPlayer
    readonly property bool available: (player?.track ?? "") !== ""
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing

    // MPRIS da los tiempos en microsegundos
    function time(us) {
        const seconds = Math.max(0, Math.floor((us || 0) / 1000000));
        return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
    }

    Mpris.Mpris2Model {
        id: mpris
    }

    // La posición no se notifica sola: se pide mientras el panel está abierto
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.expanded && card.playing
        onTriggered: card.player?.updatePosition()
    }

    component Control: Tile {
        Layout.fillWidth: false
        Layout.preferredWidth: 34
        implicitHeight: 26
        checked: false
    }

    // Selector, solo si hay varias apps con sonido (la primera fila es "automático")
    RowLayout {
        visible: players.count > 2
        spacing: 4

        Repeater {
            id: players
            model: mpris

            delegate: TextButton {
                required property int index
                required property var model

                visible: !model.isMultiplexer
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 22
                text: model.identity ?? ""
                color: mpris.currentPlayer === model.container ? root.selected : root.raised
                onClicked: mpris.currentIndex = index
            }
        }
    }

    RowLayout {
        spacing: 8

        Rectangle {
            Layout.preferredWidth: 68
            Layout.preferredHeight: 68
            radius: 12
            color: root.raised

            Kirigami.Icon {
                anchors.centerIn: parent
                width: 32
                height: 32
                visible: art.status !== Image.Ready
                source: card.player?.iconName || "media-album-cover-symbolic"
            }
            Image {
                id: art
                anchors.fill: parent
                source: card.player?.artUrl ?? ""
                sourceSize: Qt.size(136, 136)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            MouseArea {
                anchors.fill: parent
                enabled: card.player?.canRaise ?? false
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    card.player.Raise();
                    root.expanded = false;
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Label {
                Layout.fillWidth: true
                text: card.available ? card.player.track : "Nada reproduciéndose"
                font.bold: true
            }
            Label {
                Layout.fillWidth: true
                text: card.available ? [card.player.artist, card.player.identity].filter(Boolean).join(" · ") : "Pon algo en Spotify"
                color: root.dim
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            RowLayout {
                Layout.topMargin: 4
                spacing: 4

                Control {
                    visible: card.available
                    icon: "media-skip-backward-symbolic"
                    tip: "Anterior"
                    onClicked: card.player.Previous()
                }
                Control {
                    visible: card.available
                    checked: true
                    Layout.preferredWidth: 46
                    icon: card.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                    tip: card.playing ? "Pausar" : "Reproducir"
                    onClicked: card.player.PlayPause()
                }
                Control {
                    visible: card.available
                    icon: "media-skip-forward-symbolic"
                    tip: "Siguiente"
                    onClicked: card.player.Next()
                }
                TextButton {
                    visible: !card.available
                    implicitHeight: 26
                    color: root.raised
                    text: "Abrir Spotify"
                    onClicked: root.launch("kstart --application spotify")
                }
            }
        }
    }

    // Progreso, con salto si la app lo permite
    RowLayout {
        visible: card.available && (card.player?.length ?? 0) > 0
        spacing: 6

        Label {
            text: card.time(card.player?.position)
            color: root.dim
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        T.Slider {
            id: progress
            Layout.fillWidth: true
            implicitHeight: 14
            enabled: card.player?.canSeek ?? false
            to: card.player?.length ?? 1
            value: card.player?.position ?? 0
            onMoved: card.player.position = Math.round(value)

            background: Rectangle {
                y: (progress.height - height) / 2
                width: progress.width
                height: 6
                radius: 3
                color: root.raised

                Rectangle {
                    width: progress.visualPosition * parent.width
                    height: parent.height
                    radius: 3
                    color: root.accent
                }
            }
            handle: Item {}
        }
        Label {
            text: card.time(card.player?.length)
            color: root.dim
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
    }
}

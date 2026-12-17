import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "components"

// Carátula o letra, progreso, título, volumen y controles, sobre la carátula difuminada
Item {
    id: panel

    readonly property var player: root.player
    readonly property int contentHeight: column.implicitHeight + 24

    Layout.minimumWidth: 300
    Layout.preferredWidth: 300
    Layout.maximumWidth: 300
    Layout.minimumHeight: contentHeight
    Layout.preferredHeight: contentHeight
    Layout.maximumHeight: contentHeight

    // MPRIS da los tiempos en microsegundos
    function time(us) {
        const seconds = Math.max(0, Math.floor((us || 0) / 1000000));
        return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
    }

    function skip(seconds) {
        const target = player.position + seconds * 1000000;
        player.position = Math.max(0, Math.min(player.length || target, target));
    }

    // Cubre también el marco de Plasma (su margen es 4) para que no se vea su borde; el radio
    // de abajo es el del marco (14). Arriba, pegado al panel, sobresale y deja las esquinas rectas
    Rectangle {
        anchors.fill: parent
        anchors.topMargin: -16
        anchors.leftMargin: -4
        anchors.rightMargin: -4
        anchors.bottomMargin: -4
        bottomLeftRadius: 14
        bottomRightRadius: 14
        color: root.bg
    }

    // Carátula difuminada y oscurecida de fondo, para que el texto se siga leyendo
    Image {
        id: backdrop
        anchors.fill: parent
        visible: false
        source: panel.player?.artUrl ?? ""
        sourceSize: Qt.size(128, 128)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    // Recortada como el fondo para no tapar las esquinas de abajo del popup
    Item {
        anchors.fill: parent
        anchors.margins: -4
        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: backdropMask
        }

        MultiEffect {
            anchors.fill: parent
            source: backdrop
            visible: backdrop.status === Image.Ready
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: 64
        }
        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(root.bg, 0.65)
        }
    }
    Rectangle {
        id: backdropMask
        anchors.fill: parent
        anchors.margins: -4
        bottomLeftRadius: 14
        bottomRightRadius: 14
        visible: false
        layer.enabled: true
    }

    Keys.onEscapePressed: event => {
        root.expanded = false;
        event.accepted = true;
    }

    component Control: Tile {
        Layout.fillWidth: false
        Layout.preferredWidth: 40
        implicitHeight: 40
        checked: false
    }

    component Skip: TextButton {
        visible: panel.player?.canSeek ?? false
        implicitHeight: 22
        color: "transparent"
    }

    component Small: Label {
        color: root.dim
        font.pointSize: Kirigami.Theme.smallFont.pointSize
    }

    Appear {
        items: [column]
    }

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        // Carátula (al pulsarla se trae la app al frente) o letra
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: width
            radius: 16
            color: root.card

            Kirigami.Icon {
                anchors.centerIn: parent
                width: 72
                height: 72
                visible: !root.lyricsOpen && art.status !== Image.Ready
                source: "media-album-cover-symbolic"
                isMask: true
                color: root.dim
            }
            Kirigami.ShadowedImage {
                id: art
                anchors.fill: parent
                visible: !root.lyricsOpen && status === Image.Ready
                radius: 16
                source: panel.player?.artUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            MouseArea {
                anchors.fill: parent
                enabled: !root.lyricsOpen && (panel.player?.canRaise ?? false)
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    panel.player.Raise();
                    root.expanded = false;
                }
            }
            Lyrics {
                anchors.fill: parent
                anchors.bottomMargin: 30
                visible: root.expanded && root.lyricsOpen
                artist: panel.player?.artist ?? ""
                track: panel.player?.track ?? ""
                length: panel.player?.length ?? 0
                position: panel.player?.position ?? 0
                seekable: panel.player?.canSeek ?? false
                onSeek: position => panel.player.position = Math.round(position)
            }
            TextButton {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 6
                implicitHeight: 24
                visible: root.available
                text: root.lyricsOpen ? "Carátula" : "Letra"
                color: root.raised
                onClicked: root.lyricsOpen = !root.lyricsOpen
            }
        }

        // Título y artista, alineados a la izquierda
        ColumnLayout {
            Layout.topMargin: 2
            spacing: 0

            Label {
                Layout.fillWidth: true
                text: root.available ? panel.player.track : "Nada reproduciéndose"
                font.bold: true
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15
            }
            Label {
                Layout.fillWidth: true
                text: root.available ? [panel.player.artist, panel.player.album].filter(Boolean).join(" - ") : "Pon algo de música"
                color: root.dim
            }
        }

        // Progreso, con salto si la app lo permite
        ColumnLayout {
            spacing: 0

            Bar {
                enabled: panel.player?.canSeek ?? false
                to: Math.max(1, panel.player?.length ?? 1)
                value: panel.player?.position ?? 0
                onMoved: panel.player.position = Math.round(value)
            }
            RowLayout {
                Small {
                    Layout.preferredWidth: 40
                    text: panel.time(panel.player?.position)
                }
                Item {
                    Layout.fillWidth: true
                }
                Skip {
                    text: "−10 s"
                    onClicked: panel.skip(-10)
                }
                Skip {
                    text: "+10 s"
                    onClicked: panel.skip(10)
                }
                Item {
                    Layout.fillWidth: true
                }
                Small {
                    Layout.preferredWidth: 40
                    horizontalAlignment: Text.AlignRight
                    text: panel.time(panel.player?.length)
                }
            }
        }

        ColumnLayout {
            spacing: 2

            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.available ? panel.player.track : "Nada reproduciéndose"
                font.bold: true
            }
            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.available ? [panel.player.artist, panel.player.album].filter(Boolean).join(" - ") : "Pon algo de música"
                color: root.dim
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8
            enabled: root.available

            Control {
                readonly property bool on: panel.player?.shuffle === Mpris.ShuffleStatus.On

                enabled: (panel.player?.shuffle ?? Mpris.ShuffleStatus.Unknown) !== Mpris.ShuffleStatus.Unknown
                opacity: enabled ? 1 : 0.4
                checked: on
                icon: "media-playlist-shuffle-symbolic"
                tip: on ? "Aleatorio activado" : "Aleatorio"
                onClicked: panel.player.shuffle = on ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On
            }
            Control {
                icon: "media-skip-backward-symbolic"
                tip: "Anterior"
                onClicked: panel.player.Previous()
            }
            Control {
                Layout.preferredWidth: 68
                implicitHeight: 48
                checked: true
                icon: root.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                tip: root.playing ? "Pausar" : "Reproducir"
                onClicked: panel.player.PlayPause()
            }
            Control {
                icon: "media-skip-forward-symbolic"
                tip: "Siguiente"
                onClicked: panel.player.Next()
            }
            // Repetición: no → lista → canción
            Control {
                readonly property var status: panel.player?.loopStatus ?? Mpris.LoopStatus.Unknown

                enabled: status !== Mpris.LoopStatus.Unknown
                opacity: enabled ? 1 : 0.4
                checked: status === Mpris.LoopStatus.Playlist || status === Mpris.LoopStatus.Track
                icon: status === Mpris.LoopStatus.Track ? "media-playlist-repeat-song-symbolic" : "media-playlist-repeat-symbolic"
                tip: status === Mpris.LoopStatus.Track ? "Repetir canción" : (checked ? "Repetir lista" : "Repetir")
                onClicked: panel.player.loopStatus = status === Mpris.LoopStatus.None ? Mpris.LoopStatus.Playlist
                    : (status === Mpris.LoopStatus.Playlist ? Mpris.LoopStatus.Track : Mpris.LoopStatus.None)
            }
        }
        // Volumen de la app (no el del sistema)
        RowLayout {
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            spacing: 8
            enabled: panel.player?.canControl ?? false

            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: "audio-volume-low-symbolic"
                isMask: true
                color: root.dim
            }
            Bar {
                to: 1
                value: panel.player?.volume ?? 0
                onMoved: panel.player.volume = value
            }
            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: "audio-volume-high-symbolic"
                isMask: true
                color: root.dim
            }
        }

    }
}

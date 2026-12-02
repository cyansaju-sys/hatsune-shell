import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"

// En el panel, sin fondo: título en marquesina con el progreso debajo y controles. Clic en el
// título abre el reproductor, clic central pausa y la rueda cambia el volumen de la app.
MouseArea {
    id: compact

    Layout.minimumWidth: root.available ? 310 : 0
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumWidth: Layout.minimumWidth
    visible: root.available

    // Se recuerda al pulsar: el popup ya se cierra solo al perder el foco
    property bool wasExpanded: false
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onPressed: wasExpanded = root.expanded
    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton) {
            root.player?.PlayPause();
        } else {
            root.expanded = !wasExpanded;
        }
    }
    onWheel: wheel => root.player?.changeVolume(wheel.angleDelta.y / 120 * 0.05, true)

    component Control: Tile {
        Layout.fillWidth: false
        Layout.preferredWidth: 26
        implicitHeight: bar.height - 4
        checked: false
        // Sin fondo: solo se marca el botón bajo el ratón
        color: hover.hovered ? root.raised : "transparent"

        HoverHandler {
            id: hover
        }
    }

    Item {
        id: bar
        anchors.centerIn: parent
        width: parent.width
        height: Math.min(parent.height - 4, 30)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 4
            spacing: 2

            // Marquesina: solo se desplaza si el texto no cabe
            Item {
                id: marquee

                readonly property string text: root.available
                    ? [root.player.artist, root.player.track].filter(Boolean).join(" — ")
                    : ""
                readonly property bool overflows: first.implicitWidth > width
                readonly property real step: first.implicitWidth + 40

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.rightMargin: 6
                clip: true

                onTextChanged: restart()
                onOverflowsChanged: restart()

                function restart() {
                    scroll.stop();
                    strip.x = 0;
                    if (overflows && root.playing) {
                        scroll.start();
                    }
                }

                Connections {
                    target: root
                    function onPlayingChanged() {
                        marquee.restart();
                    }
                }

                // Progreso, con el mismo color que el título
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 2
                    radius: 1
                    visible: root.available && (root.player?.length ?? 0) > 0
                    color: Qt.alpha(first.color, 0.25)

                    Rectangle {
                        width: parent.width * Math.min(1, (root.player?.position ?? 0) / Math.max(1, root.player?.length ?? 1))
                        height: parent.height
                        radius: 1
                        color: first.color
                    }
                }

                Item {
                    id: strip
                    height: parent.height

                    Label {
                        id: first
                        height: parent.height
                        text: marquee.text
                        color: root.fg
                        elide: Text.ElideNone
                        font.bold: true
                    }
                    // Segunda copia para que la vuelta no tenga salto
                    Label {
                        x: marquee.step
                        height: parent.height
                        visible: marquee.overflows
                        text: marquee.text
                        color: root.fg
                        elide: Text.ElideNone
                        font.bold: true
                    }
                }

                SequentialAnimation {
                    id: scroll
                    loops: Animation.Infinite

                    PauseAnimation {
                        duration: 1500
                    }
                    NumberAnimation {
                        target: strip
                        property: "x"
                        from: 0
                        to: -marquee.step
                        duration: marquee.step * 30
                    }
                }
            }

            Control {
                visible: root.available
                icon: "media-skip-backward-symbolic"
                tip: "Anterior"
                onClicked: root.player.Previous()
            }
            Control {
                visible: root.available
                icon: root.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                tip: root.playing ? "Pausar" : "Reproducir"
                onClicked: root.player.PlayPause()
            }
            Control {
                visible: root.available
                icon: "media-skip-forward-symbolic"
                tip: "Siguiente"
                onClicked: root.player.Next()
            }
        }
    }
}

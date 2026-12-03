import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.layershell as LayerShell

// Capa a pantalla completa con el buscador en el centro, como rofi en Hyprland
Window {
    id: window

    readonly property bool searching: root.query !== ""
    readonly property int rows: 8
    readonly property int rowHeight: 44
    // Última posición del ratón en la pantalla; null hasta que se registra la primera
    property var pointer: null

    visible: false
    color: "transparent"
    flags: Qt.FramelessWindowHint
    transientParent: null
    title: "Buscador"

    LayerShell.Window.scope: "hatsune-runner"
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
        | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    // -1: cubre también los paneles
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityExclusive
    LayerShell.Window.wantsToBeOnActiveScreen: true

    function toggle() {
        if (visible) {
            close();
        } else {
            search.clear();
            root.query = "";
            list.currentIndex = 0;
            list.positionViewAtBeginning();
            pointer = null;
            visible = true;
            search.forceActiveFocus();
            appear.restart();
        }
    }

    // Texto tecleado en el escritorio: abre el buscador ya con él
    function type(text) {
        if (!visible) {
            toggle();
        }
        search.text = text;
    }

    function close() {
        visible = false;
        root.query = "";
    }

    function open(index) {
        if (list.model && index >= 0 && index < list.count) {
            list.model.trigger(index, "", null);
            close();
        }
    }

    // Da la vuelta al llegar a un extremo
    function move(step) {
        if (list.count > 0) {
            list.currentIndex = (list.currentIndex + step + list.count) % list.count;
        }
    }

    // Solo cuenta si el ratón se mueve de verdad: las filas que aparecen o se animan bajo un
    // ratón quieto no roban la selección
    function hover(position, index) {
        // Con margen de 2 px: al animarse la caja, la posición calculada baila por decimales
        if (!pointer) {
            pointer = position;
        } else if (Math.abs(position.x - pointer.x) + Math.abs(position.y - pointer.y) > 2) {
            pointer = position;
            list.currentIndex = index;
        }
    }

    // Los colores salen de la propia ventana: el widget está oculto en el panel y allí Kirigami
    // no los actualiza (el texto salía negro)
    Item {
        id: theme

        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.View

        readonly property color bg: Kirigami.Theme.backgroundColor
        readonly property color fg: Kirigami.Theme.textColor
        readonly property color accent: Kirigami.Theme.highlightColor
        readonly property color accentText: "#050505"
        readonly property color card: mix(fg, 0.08)
        readonly property color dim: mix(fg, 0.65)
        readonly property color selected: mix(accent, 0.28)

        function mix(color, amount) {
            return Qt.tint(bg, Qt.alpha(color, amount));
        }
    }

    // El fondo es transparente del todo; clic fuera de la caja cierra
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: window.close()
    }

    Rectangle {
        id: box

        anchors.centerIn: parent
        width: Math.min(440, window.width - 32)
        height: content.implicitHeight + 24
        radius: 14
        color: theme.bg
        border.width: 2
        border.color: theme.accent

        // Aparece creciendo, como la animación "popin" de Hyprland
        ParallelAnimation {
            id: appear
            NumberAnimation { target: box; property: "scale"; from: 0.9; to: 1; duration: 180; easing.type: Easing.OutBack }
            NumberAnimation { target: box; property: "opacity"; from: 0; to: 1; duration: 120 }
        }

        // Los clics dentro de la caja no la cierran
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: content

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 12
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 46
                radius: 10
                color: theme.card

                Kirigami.Icon {
                    id: glass
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    source: "search-symbolic"
                    isMask: true
                    color: theme.accent
                }
                TextInput {
                    id: search

                    anchors.left: glass.right
                    anchors.right: parent.right
                    anchors.margins: 12
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    color: theme.fg
                    selectionColor: theme.accent
                    selectedTextColor: theme.accentText
                    font.family: Kirigami.Theme.defaultFont.family
                    font.pointSize: 13

                    onTextChanged: {
                        root.query = text;
                        list.currentIndex = 0;
                    }
                    onAccepted: window.open(list.currentIndex)

                    Keys.onPressed: event => {
                        const ctrl = event.modifiers & Qt.ControlModifier;
                        event.accepted = true;
                        if (event.key === Qt.Key_Escape) {
                            window.close();
                        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab
                                   || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N))) {
                            window.move(1);
                        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab
                                   || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P))) {
                            window.move(-1);
                        } else if (event.key === Qt.Key_PageDown) {
                            list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + window.rows));
                        } else if (event.key === Qt.Key_PageUp) {
                            list.currentIndex = Math.max(0, list.currentIndex - window.rows);
                        } else {
                            event.accepted = false;
                        }
                    }

                    Text {
                        anchors.fill: parent
                        visible: search.text === ""
                        text: "Buscar…"
                        color: theme.dim
                        font: search.font
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            ListView {
                id: list

                Layout.fillWidth: true
                // Alto fijo: la caja no salta mientras se escribe
                Layout.preferredHeight: window.rows * window.rowHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0
                model: window.searching ? root.results : root.allApps

                delegate: Rectangle {
                    id: row

                    required property int index
                    required property var model

                    width: ListView.view.width
                    height: window.rowHeight
                    radius: 10
                    color: ListView.isCurrentItem ? theme.selected : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 14
                        spacing: 12

                        Kirigami.Icon {
                            Layout.preferredWidth: 26
                            Layout.preferredHeight: 26
                            source: row.model.decoration
                        }
                        Text {
                            Layout.maximumWidth: row.width * 0.5
                            text: row.model.display ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: row.ListView.isCurrentItem ? theme.accent : theme.fg
                            font.family: Kirigami.Theme.defaultFont.family
                            font.pointSize: 11
                        }
                        Text {
                            Layout.fillWidth: true
                            text: row.model.description ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: theme.dim
                            font: Kirigami.Theme.smallFont
                        }
                        // Categoría del resultado (Aplicaciones, Archivos recientes…)
                        Text {
                            visible: window.searching
                            Layout.maximumWidth: row.width * 0.3
                            text: row.model.group ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: theme.dim
                            font: Kirigami.Theme.smallFont
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: mouse => window.hover(mapToItem(null, mouse.x, mouse.y), row.index)
                        onClicked: window.open(row.index)
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    text: window.searching ? "Sin resultados" : "Cargando…"
                    color: theme.dim
                    font: Kirigami.Theme.defaultFont
                }
            }
        }
    }
}

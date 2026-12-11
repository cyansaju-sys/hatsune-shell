import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.components as PC3
import org.kde.plasma.private.sessions as Sessions
import "components"

FocusScope {
    id: panel

    property bool showAll: false
    property date now: new Date()
    readonly property bool searching: root.query !== ""
    // Favoritos van en cuadrícula; todas las apps y la búsqueda, en lista
    readonly property bool inList: searching || showAll

    Layout.minimumWidth: 440
    Layout.preferredWidth: 440
    Layout.maximumWidth: 440
    Layout.minimumHeight: 620
    Layout.preferredHeight: 620
    Layout.maximumHeight: 620

    function toggleView() {
        showAll = !showAll;
        grid.currentIndex = 0;
        list.currentIndex = 0;
        search.forceActiveFocus();
    }

    // Cada vez que se abre: búsqueda vacía, primera app elegida y foco para escribir
    function reset() {
        now = new Date();
        search.clear();
        showAll = false;
        grid.currentIndex = 0;
        list.currentIndex = 0;
        grid.positionViewAtBeginning();
        list.positionViewAtBeginning();
        search.forceActiveFocus();
    }

    function open(model, index) {
        if (model && index >= 0) {
            model.trigger(index, "", null);
            root.expanded = false;
        }
    }

    function toggleFavorite(id) {
        if (!id) {
            return;
        }
        if (root.favorites.isFavorite(id)) {
            root.favorites.removeFavorite(id);
        } else {
            root.favorites.addFavorite(id);
        }
    }

    Component.onCompleted: reset()

    Connections {
        target: root
        function onExpandedChanged() {
            if (root.expanded) {
                panel.reset();
            }
        }
    }

    // Dentro del marco de Plasma (opaco y del mismo color) para conservar sus esquinas de abajo
    // redondeadas; el radio es el del marco (14) menos su margen (4). Arriba, pegado al panel,
    // sobresale y deja las esquinas rectas
    Rectangle {
        anchors.fill: parent
        anchors.topMargin: -16
        bottomLeftRadius: 10
        bottomRightRadius: 10
        color: root.bg
    }

    Sessions.SessionManagement {
        id: session
    }
    KCoreAddons.KUser {
        id: user
    }

    // Cabecera: Miku fundida a negro
    Image {
        id: banner
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 170
        source: "../images/banner.jpg"
        fillMode: Image.PreserveAspectCrop

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.3; color: "transparent" }
                GradientStop { position: 1.0; color: root.bg }
            }
        }
    }

    Appear {
        items: [banner, content]
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // Foto, saludo y fecha, montados sobre la cabecera
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 96
            spacing: 12

            Rectangle {
                implicitWidth: 72
                implicitHeight: 72
                radius: 36
                color: root.bg
                border.width: 2
                border.color: root.accent

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 40
                    height: 40
                    visible: photo.status !== Image.Ready
                    source: "user-identity"
                }
                Kirigami.ShadowedImage {
                    id: photo
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: width / 2
                    source: user.faceIconUrl
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 8
                spacing: 0

                Label {
                    Layout.fillWidth: true
                    text: "¡Hola, " + (user.fullName || user.loginName).split(" ")[0] + "!"
                    font.pointSize: 16
                    font.bold: true
                }
                Label {
                    Layout.fillWidth: true
                    text: {
                        const date = panel.now.toLocaleDateString(Qt.locale("es_ES"), "dddd d 'de' MMMM");
                        return date.charAt(0).toUpperCase() + date.slice(1);
                    }
                    color: root.accent
                }
            }
        }

        // Búsqueda
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 42
            radius: 21
            color: root.card
            border.width: 1
            border.color: search.activeFocus ? root.accent : root.card

            Kirigami.Icon {
                id: glass
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                height: 18
                source: "search-symbolic"
                isMask: true
                color: root.accent
            }
            TextInput {
                id: search
                focus: true
                anchors.left: glass.right
                anchors.right: parent.right
                anchors.margins: 10
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                color: root.fg
                selectionColor: root.accent
                selectedTextColor: root.accentText
                font.family: Kirigami.Theme.defaultFont.family
                font.pointSize: 11

                onTextChanged: {
                    root.query = text;
                    list.currentIndex = 0;
                }
                onAccepted: panel.inList ? panel.open(list.model, list.currentIndex)
                                         : panel.open(grid.model, grid.currentIndex)

                // El foco se queda aquí: las flechas mueven la selección
                Keys.onUpPressed: panel.inList ? list.decrementCurrentIndex() : grid.moveCurrentIndexUp()
                Keys.onDownPressed: panel.inList ? list.incrementCurrentIndex() : grid.moveCurrentIndexDown()
                Keys.onLeftPressed: event => {
                    event.accepted = !panel.inList;
                    if (event.accepted) {
                        grid.moveCurrentIndexLeft();
                    }
                }
                Keys.onRightPressed: event => {
                    event.accepted = !panel.inList;
                    if (event.accepted) {
                        grid.moveCurrentIndexRight();
                    }
                }
                Keys.onTabPressed: panel.toggleView()
                Keys.onEscapePressed: {
                    if (text !== "") {
                        clear();
                    } else {
                        root.expanded = false;
                    }
                }

                Label {
                    anchors.fill: parent
                    visible: search.text === ""
                    text: "Buscar…"
                    color: root.dim
                }
            }
        }

        // Título de la sección y cambio de vista
        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                text: panel.searching ? "Resultados" : (panel.showAll ? "Todas las apps" : "★ Favoritos")
                color: root.accent
                font.bold: true
            }
            TextButton {
                opacity: panel.searching ? 0 : 1
                enabled: !panel.searching
                radius: 14
                text: panel.showAll ? "‹ Favoritos" : "Todas las apps ›"
                onClicked: panel.toggleView()
            }
        }

        // Favoritos
        GridView {
            id: grid
            visible: !panel.inList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cellWidth: Math.floor(width / 4)
            cellHeight: 96
            model: root.favorites
            PC3.ScrollBar.vertical: PC3.ScrollBar {}

            delegate: AppIcon {
                required property int index
                required property var model

                width: grid.cellWidth
                height: grid.cellHeight
                icon: model.decoration
                name: model.display ?? ""
                current: GridView.isCurrentItem
                onHovered: grid.currentIndex = index
                onClicked: panel.open(grid.model, index)
                onToggleFavorite: panel.toggleFavorite(model.favoriteId)
            }

            Label {
                anchors.centerIn: parent
                visible: grid.count === 0
                text: "Clic derecho en una app para añadirla"
                color: root.dim
            }
        }

        // Todas las apps o resultados de la búsqueda
        ListView {
            id: list
            visible: panel.inList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            model: panel.searching ? root.results : root.allApps
            PC3.ScrollBar.vertical: PC3.ScrollBar {}

            delegate: Rectangle {
                id: result

                required property int index
                required property var model
                readonly property string favoriteId: model.favoriteId ?? ""

                width: ListView.view.width
                height: 44
                radius: 12
                color: ListView.isCurrentItem ? root.selected : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 14
                    spacing: 12

                    Kirigami.Icon {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        source: result.model.decoration
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Label {
                            Layout.fillWidth: true
                            text: result.model.display ?? ""
                        }
                        Label {
                            Layout.fillWidth: true
                            visible: panel.searching && text !== ""
                            text: result.model.description ?? ""
                            color: root.dim
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }
                    Label {
                        visible: result.favoriteId !== "" && root.favorites.count >= 0
                            && root.favorites.isFavorite(result.favoriteId)
                        text: "★"
                        color: root.accent
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onPositionChanged: list.currentIndex = result.index
                    onClicked: mouse => mouse.button === Qt.RightButton
                        ? panel.toggleFavorite(result.favoriteId)
                        : panel.open(list.model, result.index)
                }
            }

            Label {
                anchors.centerIn: parent
                visible: list.count === 0
                text: panel.searching ? "Sin resultados" : "Cargando…"
                color: root.dim
            }
        }

        // Sesión
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: root.raised
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 14

            component Action: Tile {
                Layout.fillWidth: false
                Layout.preferredWidth: 38
                implicitHeight: 38
                radius: 19
                checked: false
            }

            Action { icon: "system-lock-screen-symbolic"; tip: "Bloquear"; onClicked: { root.expanded = false; session.lock(); } }
            Action { icon: "system-suspend-symbolic"; tip: "Suspender"; onClicked: { root.expanded = false; session.suspend(); } }
            Action { icon: "system-log-out-symbolic"; tip: "Cerrar sesión"; onClicked: { root.expanded = false; session.requestLogout(); } }
            Action { icon: "system-reboot-symbolic"; tip: "Reiniciar"; onClicked: { root.expanded = false; session.requestReboot(); } }
            Action { icon: "system-shutdown-symbolic"; tip: "Apagar"; onClicked: { root.expanded = false; session.requestShutdown(); } }
        }
    }
}

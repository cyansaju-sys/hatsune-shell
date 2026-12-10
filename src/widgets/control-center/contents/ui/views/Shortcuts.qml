import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../components"

// Elegir qué apps salen en los accesos: clic para añadir o quitar
ColumnLayout {
    id: view

    spacing: 8

    function toggle(id) {
        const chosen = Array.from(root.settings.shortcuts);
        const position = chosen.indexOf(id);
        if (position < 0) {
            chosen.push(id);
        } else {
            chosen.splice(position, 1);
        }
        root.settings.shortcuts = chosen;
    }

    AppCatalog {
        id: catalog
        visible: false
    }

    PC3.TextField {
        id: search
        Layout.fillWidth: true
        placeholderText: "Buscar app…"
        Component.onCompleted: forceActiveFocus()
    }

    List {
        model: catalog.model
        placeholder: "Cargando…"
        spacing: 0

        delegate: Item {
            id: entry

            required property var model
            readonly property string appId: catalog.appId(model.favoriteId)
            readonly property bool chosen: Array.from(root.settings.shortcuts).includes(appId)
            readonly property bool matches: String(model.display ?? "").toLowerCase().includes(search.text.trim().toLowerCase())

            width: ListView.view.width
            height: matches ? 44 : 0
            visible: matches

            ListRow {
                anchors.left: parent.left
                anchors.right: parent.right
                height: 40
                title: (entry.chosen ? "✓  " : "") + (entry.model.display ?? "")
                active: entry.chosen
                onClicked: view.toggle(entry.appId)

                Kirigami.Icon {
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    source: entry.model.decoration
                }
            }
        }
    }
}

import QtQuick
import QtQml.Models
import org.kde.plasma.private.kicker as Kicker

// Apps instaladas. Se identifican por su archivo .desktop y Plasma las abre, sin pasar por la shell
Item {
    id: catalog

    property var model: null
    // Cambia cada vez que llega o se va una app, para recalcular lo que dependa de la lista
    property int revision: 0

    function appId(favoriteId) {
        return String(favoriteId ?? "").replace(/^applications:/, "");
    }

    function find(id) {
        for (let i = 0; i < items.count; ++i) {
            const item = items.objectAt(i);
            if (item && item.appId === id) {
                return item;
            }
        }
        return null;
    }

    function open(row) {
        model.trigger(row, "", null);
        root.expanded = false;
    }

    Kicker.RootModel {
        id: apps
        appletInterface: root
        appNameFormat: 0
        flat: true
        sorted: true
        showSeparators: false
        showAllApps: true
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        onRefreshed: catalog.model = modelForRow(0)
        Component.onCompleted: refresh()
    }

    Instantiator {
        id: items
        model: catalog.model
        delegate: QtObject {
            required property int index
            required property var model
            readonly property int row: index
            readonly property string appId: catalog.appId(model.favoriteId)
            readonly property string name: model.display ?? ""
            readonly property var icon: model.decoration
        }
        onObjectAdded: catalog.revision++
        onObjectRemoved: catalog.revision++
    }
}

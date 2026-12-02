import QtQuick
import QtQuick.Layouts
import org.kde.notificationmanager as NotificationManager
import "../components"

ColumnLayout {
    spacing: 8

    NotificationManager.Notifications {
        id: history
        showExpired: true
        showDismissed: true
        sortMode: NotificationManager.Notifications.SortByDate
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    // Verlas las marca como leídas
    Component.onCompleted: history.lastRead = new Date()
    Component.onDestruction: history.lastRead = new Date()

    RowLayout {
        Label {
            Layout.fillWidth: true
            text: "No molestar"
        }
        Switch {
            checked: NotificationManager.Server.inhibited
            onClicked: root.run("qdbus6 org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut 'toggle do not disturb'")
        }
        TextButton {
            text: "Borrar todo"
            onClicked: {
                for (let i = history.count - 1; i >= 0; --i) {
                    history.close(history.index(i, 0));
                }
                history.clear(NotificationManager.Notifications.ClearExpired);
            }
        }
    }

    List {
        model: history
        placeholder: "Sin notificaciones"

        delegate: ListRow {
            required property int index
            required property var model

            width: ListView.view.width
            icon: model.applicationIconName || "notifications-symbolic"
            title: model.summary || model.applicationName || ""
            subtitle: String(model.body ?? "").replace(/<[^>]*>/g, "")
            closable: true
            onClosed: history.close(history.index(index, 0))
            onClicked: {
                if (model.hasDefaultAction) {
                    history.invokeDefaultAction(history.index(index, 0));
                    root.expanded = false;
                }
            }
        }
    }

    TextButton {
        text: "Ajustes de notificaciones"
        onClicked: root.openKcm("kcm_notifications")
    }
}

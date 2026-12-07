import QtQuick
import QtQuick.Layouts
import org.kde.notificationmanager as NotificationManager
import "../components"

ColumnLayout {
    spacing: 8

    // Verlas las marca como leídas
    Component.onCompleted: root.store?.markRead()
    Component.onDestruction: root.store?.markRead()

    RowLayout {
        Label {
            Layout.fillWidth: true
            text: "No molestar"
        }
        Switch {
            checked: NotificationManager.Server.inhibited
            onClicked: root.toggleDnd()
        }
        TextButton {
            text: "Borrar todo"
            onClicked: root.store.clear()
        }
    }

    // Descargas, instalaciones y copias en curso
    NotificationManager.Notifications {
        id: jobs
        showNotifications: false
        showJobs: true
        showExpired: true
        showDismissed: true
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    Repeater {
        model: jobs

        delegate: NotificationCard {
            required property int index
            required property var model

            Layout.fillWidth: true
            entry: model
            job: model
            visible: running
            // Un trabajo en curso se cancela con su botón, no se descarta
            closable: false
            onAction: name => control(jobs, jobs.index(index, 0), name)
        }
    }

    List {
        model: root.store?.entries ?? null
        placeholder: jobs.activeJobsCount > 0 ? "" : "Sin notificaciones"

        delegate: NotificationCard {
            id: item

            required property string key
            required property int revision

            width: ListView.view.width
            // "revision" cambia cuando la app actualiza la notificación
            entry: revision >= 0 ? root.store.entry(key) : null
            message: root.store.isMessage(entry)
            web: !!entry.url
            canType: revision >= 0 && root.store.canType(key)
            onClosed: root.store.remove(key)
            onClicked: root.store.open(key)
            onOpenRequested: root.store.open(key)
            onReply: text => root.store.reply(key, text)
        }
    }

    TextButton {
        text: "Ajustes de notificaciones"
        onClicked: root.openKcm("kcm_notifications")
    }
}

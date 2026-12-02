import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "../components"

// Ventanas emergentes de las notificaciones. Las de Plasma solo salen si su applet está en el
// panel o en la bandeja, así que sin ellos se pintan aquí.
Item {
    id: service

    NotificationManager.Notifications {
        id: popups
        limit: 4
        showExpired: false
        showDismissed: false
        sortMode: NotificationManager.Notifications.SortByDate
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    PlasmaCore.Dialog {
        id: dialog

        readonly property var screen: Plasmoid.containment?.screenGeometry ?? Qt.rect(0, 0, 1366, 768)

        // Con la bandeja presente ya salen las de Plasma
        // Se cuenta por el Repeater: popups.count no siempre avisa cuando cambia
        readonly property bool wanted: !root.trayPresent && cards.count > 0
        // Se asigna a mano: como enlace, PlasmaCore.Dialog no llega a mostrarse
        onWantedChanged: Qt.callLater(() => dialog.visible = dialog.wanted)
        visible: false
        type: PlasmaCore.Dialog.Notification
        location: PlasmaCore.Types.Floating
        flags: Qt.WindowDoesNotAcceptFocus
        backgroundHints: PlasmaCore.Dialog.NoBackground
        // Abajo a la derecha, por encima de los paneles y del dock inferior
        readonly property var free: Plasmoid.containment?.availableScreenRect
        readonly property int bottom: free && free.height > 0 ? free.y + free.height : screen.height

        x: screen.x + screen.width - width - 8
        y: screen.y + bottom - height - 8

        mainItem: Item {
            width: 340
            height: Math.max(1, stack.implicitHeight)

            ColumnLayout {
                id: stack
                width: parent.width
                spacing: 8

                Repeater {
                    id: cards
                    model: popups

                    delegate: NotificationCard {
                        id: popup

                        required property int index
                        required property var model

                        entry: model
                        surface: root.bg
                        critical: model.urgency === NotificationManager.Notifications.CriticalUrgency
                        function modelIndex() {
                            return popups.index(index, 0);
                        }
                        function open() {
                            if (model.hasDefaultAction) {
                                popups.invokeDefaultAction(modelIndex());
                            }
                            popups.expire(modelIndex());
                        }
                        // Las acciones se copian al crearse: como enlace se quedaban vacías
                        Component.onCompleted: {
                            labels = Array.from(model.actionLabels ?? []);
                            actions = Array.from(model.actionNames ?? []);
                        }

                        // "No molestar" deja pasar solo las críticas
                        visible: critical || !NotificationManager.Server.inhibited
                        Layout.fillWidth: true

                        onClicked: open()
                        onClosed: popups.close(modelIndex())
                        onAction: name => {
                            popups.invokeAction(modelIndex(), name);
                            popups.expire(modelIndex());
                        }

                        // timeout: -1 = el de siempre, 0 = no caduca. Al pasar el ratón se detiene
                        Timer {
                            interval: popup.model.timeout > 0 ? popup.model.timeout : 5000
                            running: !popup.hovered && !popup.critical && popup.model.timeout !== 0
                                && popup.model.type !== NotificationManager.Notifications.JobType
                            onTriggered: popups.expire(popup.modelIndex())
                        }
                    }
                }
            }
        }
    }
}

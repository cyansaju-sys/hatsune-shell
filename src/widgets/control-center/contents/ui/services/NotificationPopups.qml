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
        showJobs: true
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
        // Solo toma el teclado mientras se escribe una respuesta
        property int replies: 0
        flags: replies > 0 ? Qt.Widget : Qt.WindowDoesNotAcceptFocus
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
                        job: model.type === NotificationManager.Notifications.JobType ? model : null
                        surface: root.bg
                        critical: model.urgency === NotificationManager.Notifications.CriticalUrgency
                        function modelIndex() {
                            return popups.index(index, 0);
                        }
                        function storeKey() {
                            return root.store?.keyOf(modelIndex()) ?? "";
                        }
                        // expire() destruye la tarjeta: va siempre al final
                        function open() {
                            const target = modelIndex();
                            root.store?.open(storeKey());
                            popups.expire(target);
                        }
                        readonly property var record: root.store ? root.store.read(modelIndex()) : null
                        message: record !== null && root.store.isMessage(record)
                        web: !!record?.url
                        canType: model.hasReplyAction === true
                        onReplyingChanged: {
                            dialog.replies += replying ? 1 : -1;
                            if (replying) {
                                Qt.callLater(() => dialog.requestActivate());
                            }
                        }
                        Component.onDestruction: if (replying) dialog.replies -= 1
                        onOpenRequested: open()
                        onReply: text => {
                            const target = modelIndex();
                            root.store?.reply(storeKey(), text);
                            popups.expire(target);
                        }
                        // Las acciones se copian al crearse: como enlace se quedaban vacías
                        Component.onCompleted: {
                            labels = Array.from(model.actionLabels ?? []);
                            actions = Array.from(model.actionNames ?? []);
                        }

                        // "No molestar" deja pasar solo las críticas
                        visible: critical || !NotificationManager.Server.inhibited
                        Layout.fillWidth: true

                        onClicked: if (!running) open()
                        onClosed: {
                            // Cerrar el aviso de una descarga en curso solo lo oculta
                            if (running) {
                                popups.expire(modelIndex());
                                return;
                            }
                            const key = storeKey();
                            if (root.store) {
                                root.store.remove(key);
                            } else {
                                popups.close(modelIndex());
                            }
                        }
                        onAction: name => {
                            const target = modelIndex();
                            if (job !== null) {
                                control(popups, target, name);
                                return;
                            }
                            popups.invokeAction(target, name);
                            popups.expire(target);
                        }

                        // timeout: -1 = el de siempre, 0 = no caduca. Al pasar el ratón se detiene
                        Timer {
                            interval: popup.model.timeout > 0 ? popup.model.timeout : 5000
                            running: !popup.hovered && !popup.replying && !popup.critical && popup.model.timeout !== 0
                                && !popup.running
                            onTriggered: popups.expire(popup.modelIndex())
                        }
                    }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import org.kde.bluezqt as BluezQt
import org.kde.plasma.private.bluetooth as PlasmaBt
import "../components"

ColumnLayout {
    spacing: 8

    PlasmaBt.DevicesProxyModel {
        id: devices
        hideBlockedDevices: true
        Component.onCompleted: sourceModel = PlasmaBt.SharedDevicesStateProxyModel
    }

    RowLayout {
        Label {
            Layout.fillWidth: true
            text: "Bluetooth"
        }
        Switch {
            checked: BluezQt.Manager.bluetoothOperational
            onClicked: {
                const enable = !BluezQt.Manager.bluetoothOperational;
                BluezQt.Manager.bluetoothBlocked = !enable;
                BluezQt.Manager.adapters.forEach(adapter => adapter.powered = enable);
            }
        }
    }

    List {
        model: BluezQt.Manager.bluetoothOperational ? devices : null
        placeholder: BluezQt.Manager.bluetoothOperational ? "Sin dispositivos emparejados" : "Bluetooth apagado"

        delegate: ListRow {
            required property var model

            width: ListView.view.width
            icon: model.Icon
            title: model.Name
            active: model.Connected
            subtitle: model.Connecting ? "Conectando…"
                : !model.Connected ? "Desconectado"
                : model.Battery ? "Conectado · " + model.Battery.percentage + "% batería" : "Conectado"
            onClicked: model.Connected ? model.Device.disconnectFromDevice() : model.Device.connectToDevice()
        }
    }

    RowLayout {
        TextButton {
            text: "Emparejar dispositivo"
            onClicked: {
                PlasmaBt.LaunchApp.launchWizard();
                root.expanded = false;
            }
        }
        TextButton {
            text: "Ajustes"
            onClicked: root.openKcm("kcm_bluetooth")
        }
    }
}

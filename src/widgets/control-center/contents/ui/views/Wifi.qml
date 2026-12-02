import QtQuick
import QtQuick.Layouts
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.components as PC3
import org.kde.plasma.networkmanagement as PlasmaNM
import "../components"

ColumnLayout {
    id: view

    // Red nueva con contraseña que se está escribiendo
    property var pending: null

    spacing: 8

    PlasmaNM.EnabledConnections {
        id: connections
    }
    PlasmaNM.Handler {
        id: handler
    }
    PlasmaNM.NetworkModel {
        id: networks
    }
    PlasmaNM.AppletProxyModel {
        id: sorted
        sourceModel: networks
    }
    KItemModels.KSortFilterProxyModel {
        id: wireless
        sourceModel: sorted
        filterRowCallback: (row, parent) =>
            sorted.data(sorted.index(row, 0, parent), PlasmaNM.NetworkModel.TypeRole) === PlasmaNM.Enums.Wireless
    }
    Timer {
        interval: 10200
        repeat: true
        triggeredOnStart: true
        running: root.expanded && connections.wirelessEnabled
        onTriggered: handler.requestScan()
    }

    RowLayout {
        Label {
            Layout.fillWidth: true
            text: "Wi-Fi"
        }
        Switch {
            checked: connections.wirelessEnabled
            onClicked: handler.enableWireless(!connections.wirelessEnabled)
        }
    }

    List {
        model: connections.wirelessEnabled ? wireless : null
        placeholder: connections.wirelessEnabled ? "Buscando redes…" : "Wi-Fi apagado"

        delegate: ListRow {
            required property var model
            readonly property bool connected: model.ConnectionState === PlasmaNM.Enums.Activated

            width: ListView.view.width
            icon: model.ConnectionIcon + "-symbolic"
            title: model.ItemUniqueName
            active: connected
            subtitle: connected ? "Conectado · clic para desconectar" : (model.Uuid ? "Guardada" : model.SecurityTypeString)
            onClicked: {
                const personal = [PlasmaNM.Enums.StaticWep, PlasmaNM.Enums.WpaPsk, PlasmaNM.Enums.Wpa2Psk, PlasmaNM.Enums.SAE];
                if (connected) {
                    handler.deactivateConnection(model.ConnectionPath, model.DevicePath);
                } else if (model.Uuid) {
                    handler.activateConnection(model.ConnectionPath, model.DevicePath, model.SpecificPath);
                } else if (personal.includes(model.SecurityType)) {
                    view.pending = { name: model.ItemUniqueName, device: model.DevicePath, specific: model.SpecificPath };
                    password.text = "";
                    password.forceActiveFocus();
                } else {
                    handler.addAndActivateConnection(model.DevicePath, model.SpecificPath);
                }
            }
        }
    }

    RowLayout {
        visible: view.pending !== null

        PC3.TextField {
            id: password
            Layout.fillWidth: true
            echoMode: TextInput.Password
            placeholderText: "Contraseña de " + (view.pending?.name ?? "")
            onAccepted: {
                if (text !== "") {
                    handler.addAndActivateConnection(view.pending.device, view.pending.specific, text);
                    view.pending = null;
                }
            }
        }
        TextButton {
            text: "Cancelar"
            onClicked: view.pending = null
        }
    }

    TextButton {
        text: "Ajustes de red"
        onClicked: root.openKcm("kcm_networkmanagement")
    }
}

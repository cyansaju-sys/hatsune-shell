import QtQuick
import QtQuick.Layouts
import org.kde.bluezqt as BluezQt
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.private.volume
import org.kde.plasma.private.batterymonitor
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.workspace.dbus as DBus
import "../components"

Card {
    id: card

    readonly property var sink: PreferredDevice.sink
    readonly property var source: PreferredDevice.source

    PlasmaNM.EnabledConnections {
        id: connections
    }
    PlasmaNM.Handler {
        id: network
    }
    InhibitionControl {
        id: inhibition
        isSilent: true
    }
    DBus.Properties {
        id: nightLight
        busType: DBus.BusType.Session
        service: "org.kde.KWin.NightLight"
        path: "/org/kde/KWin/NightLight"
        iface: "org.kde.KWin.NightLight"
    }

    GridLayout {
        columns: 4
        rowSpacing: 6
        columnSpacing: 6

        Tile {
            icon: "network-wireless-symbolic"
            tip: "Wi-Fi"
            checked: connections.wirelessEnabled
            hasMenu: true
            onClicked: network.enableWireless(!connections.wirelessEnabled)
            onMenu: root.view = "wifi"
        }
        Tile {
            icon: "network-bluetooth-symbolic"
            tip: "Bluetooth"
            checked: BluezQt.Manager.bluetoothOperational
            hasMenu: true
            onClicked: {
                const enable = !BluezQt.Manager.bluetoothOperational;
                BluezQt.Manager.bluetoothBlocked = !enable;
                BluezQt.Manager.adapters.forEach(adapter => adapter.powered = enable);
            }
            onMenu: root.view = "bluetooth"
        }
        Tile {
            icon: checked ? "notifications-symbolic" : "notifications-disabled-symbolic"
            tip: "Notificaciones (apagado = no molestar)"
            checked: !NotificationManager.Server.inhibited
            hasMenu: true
            // El mismo atajo del applet de notificaciones
            onClicked: root.run("qdbus6 org.kde.kglobalaccel /component/plasmashell org.kde.kglobalaccel.Component.invokeShortcut 'toggle do not disturb'")
            onMenu: root.view = "notifications"
        }
        Tile {
            icon: checked ? "microphone-sensitivity-high-symbolic" : "microphone-sensitivity-muted-symbolic"
            tip: "Micrófono"
            checked: card.source ? !card.source.muted : false
            hasMenu: true
            onClicked: if (card.source) card.source.muted = !card.source.muted
            onMenu: root.view = "audio"
        }
        Tile {
            icon: checked ? "audio-volume-high-symbolic" : "audio-volume-muted-symbolic"
            tip: "Sonido"
            checked: card.sink ? !card.sink.muted : false
            hasMenu: true
            onClicked: if (card.sink) card.sink.muted = !card.sink.muted
            onMenu: root.view = "audio"
        }
        Tile {
            icon: "redshift-status-on-symbolic"
            tip: "Luz nocturna"
            checked: Boolean(nightLight.properties.enabled) && !Boolean(nightLight.properties.inhibited)
            hasMenu: true
            onClicked: root.run("kwriteconfig6 --notify --file kwinrc --group NightColor --key Active " + !Boolean(nightLight.properties.enabled))
            onMenu: root.view = "nightlight"
        }
        Tile {
            icon: "preferences-desktop-screensaver-symbolic"
            tip: "Mantener despierto"
            checked: inhibition.isManuallyInhibited
            onClicked: checked ? inhibition.uninhibit() : inhibition.inhibit("Centro de control Hatsune")
        }
        Tile {
            icon: "airplane-mode-symbolic"
            tip: "Modo avión"
            checked: PlasmaNM.Configuration.airplaneModeEnabled
            onClicked: {
                const enable = !checked;
                network.enableAirplaneMode(enable);
                PlasmaNM.Configuration.airplaneModeEnabled = enable;
            }
        }
    }
}

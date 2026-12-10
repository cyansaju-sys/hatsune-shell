import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.brightnesscontrolplugin
import org.kde.plasma.workspace.dbus as DBus
import "../components"

ColumnLayout {
    spacing: 8

    DBus.Properties {
        id: nightLight
        busType: DBus.BusType.Session
        service: "org.kde.KWin.NightLight"
        path: "/org/kde/KWin/NightLight"
        iface: "org.kde.KWin.NightLight"
    }

    RowLayout {
        Label {
            Layout.fillWidth: true
            text: "Activada"
        }
        Switch {
            checked: Boolean(nightLight.properties.enabled)
            onClicked: root.run("kwriteconfig6 --notify --file kwinrc --group NightColor --key Active " + !checked)
        }
    }
    RowLayout {
        visible: Boolean(nightLight.properties.enabled)

        Label {
            Layout.fillWidth: true
            text: "En pausa"
        }
        Switch {
            checked: NightLightInhibitor.inhibited
            onClicked: NightLightInhibitor.toggleInhibition()
        }
    }
    Label {
        visible: Boolean(nightLight.properties.enabled)
        text: "Temperatura actual: " + (nightLight.properties.currentTemperature ?? "—") + " K"
        color: root.dim
    }
    Item {
        Layout.fillHeight: true
    }
    TextButton {
        text: "Horario y temperatura"
        onClicked: root.openKcm("kcm_nightlight")
    }
}

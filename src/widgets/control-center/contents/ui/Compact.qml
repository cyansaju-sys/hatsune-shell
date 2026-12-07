import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.private.battery
import "components"

// Apps en segundo plano (cada una con su clic) y los indicadores, que abren el centro de control
MouseArea {
    id: compact

    Layout.minimumWidth: row.implicitWidth + Kirigami.Units.smallSpacing * 2
    Layout.maximumWidth: Layout.minimumWidth

    Binding {
        target: root
        property: "panelThickness"
        value: compact.Window.height
        when: compact.Window.height > 0 && compact.Window.height < 200
    }

    // Se recuerda al pulsar: el popup ya se cierra solo al perder el foco
    property bool wasExpanded: false
    onPressed: wasExpanded = root.expanded
    onClicked: root.expanded = !wasExpanded

    PlasmaNM.NetworkStatus {
        id: networkStatus
    }
    PlasmaNM.ConnectionIcon {
        id: connection
        connectivity: networkStatus.connectivity
    }
    BatteryControlModel {
        id: battery
    }
    NotificationManager.Notifications {
        id: notifications
        showExpired: true
        showDismissed: true
    }

    HideTray {
        origin: compact
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.largeSpacing

        Apps {
            Layout.fillHeight: true
        }
        PanelIcon {
            icon: "klipper-symbolic"
            clickable: true
            onClicked: root.showClipboard()
        }
        PanelIcon {
            icon: NotificationManager.Server.inhibited ? "notifications-disabled-symbolic" : "notifications-symbolic"
            badge: notifications.unreadNotificationsCount > 0
        }
        PanelIcon {
            icon: connection.connectionIcon + "-symbolic"
        }
        PanelIcon {
            icon: {
                if (!battery.hasInternalBatteries) {
                    return "system-shutdown-symbolic";
                }
                const level = String(Math.round(battery.percent / 10) * 10).padStart(3, "0");
                return "battery-" + level + (battery.pluggedIn ? "-charging" : "") + "-symbolic";
            }
            label: battery.hasInternalBatteries ? battery.percent + "%" : ""
        }
    }
}

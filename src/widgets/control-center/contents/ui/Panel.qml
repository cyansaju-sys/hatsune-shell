import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.battery
import "components"

Item {
    id: panel

    // Toda la pantalla bajo el panel, incluida la zona del dock inferior. No se usa
    // availableScreenRect porque descuenta ese hueco. Se restan los bordes del popup.
    readonly property int fullHeight: {
        const screen = Plasmoid.containment?.screenGeometry;
        return (screen && screen.height > 0 ? screen.height : Screen.height) - root.panelThickness - 10;
    }
    readonly property bool isTab: ["home", "notifications", "clipboard"].includes(root.view)
    readonly property var titles: ({ wifi: "Wi-Fi", bluetooth: "Bluetooth", audio: "Sonido", nightlight: "Luz nocturna", shortcuts: "Accesos" })

    Layout.minimumWidth: 360
    Layout.preferredWidth: 360
    Layout.maximumWidth: 360
    Layout.minimumHeight: fullHeight
    Layout.preferredHeight: fullHeight
    Layout.maximumHeight: fullHeight

    // Sobresale para cubrir el marco translúcido de Plasma; la ventana recorta lo que sobra
    Rectangle {
        anchors.fill: parent
        anchors.margins: -16
        color: root.bg
    }

    Keys.onEscapePressed: event => {
        if (root.view === "home") {
            root.expanded = false;
        } else {
            root.view = "home";
        }
        event.accepted = true;
    }

    BatteryControlModel {
        id: battery
    }
    Appear {
        items: [content]
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        // Batería, en una sola línea
        Label {
            visible: battery.hasInternalBatteries
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            text: (battery.pluggedIn ? "⚡ " : "") + battery.percent + "%"
                + (battery.smoothedRemainingMsec > 0
                    ? " · " + KCoreAddons.Format.formatDuration(battery.smoothedRemainingMsec, KCoreAddons.FormatTypes.HideSeconds)
                    : "")
            color: battery.percent <= 20 && !battery.pluggedIn ? root.alert : root.dim
            font.bold: true
        }

        // Pestañas
        RowLayout {
            visible: panel.isTab
            Layout.fillWidth: true
            spacing: 4

            Repeater {
                model: [
                    { key: "home", text: "Inicio" },
                    { key: "notifications", text: "Notificaciones" },
                    { key: "clipboard", text: "Portapapeles" }
                ]
                delegate: TextButton {
                    required property var modelData
                    Layout.fillWidth: true
                    text: modelData.text
                    color: root.view === modelData.key ? root.selected : root.card
                    onClicked: root.view = modelData.key
                }
            }
        }

        // Cabecera de submenú
        RowLayout {
            visible: !panel.isTab
            Layout.fillWidth: true

            TextButton {
                text: "‹ Volver"
                onClicked: root.view = "home"
            }
            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: panel.titles[root.view] ?? ""
                font.bold: true
            }
        }

        // Cada vista se carga aparte: si falta un módulo de Plasma solo falla esa vista
        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            source: "views/" + root.view.charAt(0).toUpperCase() + root.view.slice(1) + ".qml"

            Label {
                anchors.centerIn: parent
                visible: parent.status === Loader.Error
                text: "No se pudo cargar esta vista"
                color: root.alert
            }
        }
    }
}

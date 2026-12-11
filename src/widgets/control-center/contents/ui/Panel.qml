import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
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
    readonly property bool isTab: ["home", "notifications"].includes(root.view)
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
    // La entrada la hace el efecto de KWin hatsune-sidebar: desliza la ventana entera desde la
    // derecha. Se quita el deslizamiento de Plasma (de arriba abajo, porque el panel está arriba).
    // Sin animación propia: un fundido del contenedor se aplica a cada hijo y altera los colores
    Binding {
        target: panel.Window.window
        property: "animated"
        value: false
        when: panel.Window.window !== null
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        // Batería: icono, porcentaje y cuánto queda (o falta para cargar)
        RowLayout {
            visible: battery.hasInternalBatteries
            Layout.fillWidth: true
            Layout.leftMargin: 6
            Layout.rightMargin: 6
            spacing: 6

            readonly property color tint: battery.percent <= 20 && !battery.pluggedIn ? root.alert : root.accent

            Kirigami.Icon {
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                source: "battery-" + String(Math.round(battery.percent / 10) * 10).padStart(3, "0")
                    + (battery.pluggedIn ? "-charging" : "") + "-symbolic"
                isMask: true
                color: parent.tint
            }
            Label {
                text: battery.percent + "%"
                font.bold: true
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.4
            }
            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                color: root.dim
                text: {
                    const minutes = Math.round(battery.smoothedRemainingMsec / 60000);
                    if (minutes <= 0) {
                        return battery.pluggedIn ? "Conectado" : "";
                    }
                    const hours = Math.floor(minutes / 60);
                    const time = (hours > 0 ? hours + " h " : "") + (minutes % 60) + " min";
                    return battery.pluggedIn ? time + " para cargar" : "Quedan " + time;
                }
            }
        }

        // Pestañas: un solo selector, con la activa rellena
        Rectangle {
            visible: panel.isTab
            Layout.fillWidth: true
            implicitHeight: 40
            radius: height / 2
            color: root.card

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                Repeater {
                    model: [
                        { key: "home", text: "Inicio", icon: "go-home-symbolic" },
                        { key: "notifications", text: "Notificaciones", icon: "notifications-symbolic" }
                    ]
                    delegate: Rectangle {
                        id: tab

                        required property var modelData
                        readonly property bool current: root.view === modelData.key
                        readonly property color tint: current ? root.accentText : root.fg

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        radius: height / 2
                        color: current ? root.accent : (area.containsMouse ? root.raised : "transparent")

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6

                            Kirigami.Icon {
                                Layout.preferredWidth: 16
                                Layout.preferredHeight: 16
                                source: tab.modelData.icon
                                isMask: true
                                color: tab.tint
                            }
                            Label {
                                text: tab.modelData.text
                                color: tab.tint
                                font.bold: tab.current
                            }
                        }
                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.view = tab.modelData.key
                        }
                    }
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

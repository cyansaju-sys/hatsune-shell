import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Tarjeta plegable: icono, nombre y valor; al abrirla muestra el detalle
Rectangle {
    id: section

    property string key
    property string icon
    property string title
    property string value
    // Barra de uso de 0 a 1; negativa, sin barra
    property real ratio: -1
    property bool warn: false
    // Detalle: lista de [nombre, valor]
    property var details: []
    readonly property bool open: panel.openSection === key

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    radius: 16
    color: root.card
    clip: true

    Column {
        id: column
        width: parent.width

        Rectangle {
            width: parent.width
            height: 40
            radius: 16
            color: section.open ? root.selected : (area.containsMouse ? root.raised : "transparent")

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 10
                spacing: 10

                Kirigami.Icon {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18
                    source: section.icon
                    isMask: true
                    color: section.warn ? root.alert : root.accent
                }
                Label {
                    Layout.fillWidth: true
                    text: section.title
                    font.bold: true
                }
                Rectangle {
                    visible: section.ratio >= 0
                    Layout.preferredWidth: 56
                    implicitHeight: 6
                    radius: 3
                    color: root.raised

                    Rectangle {
                        width: Math.max(height, Math.min(1, section.ratio || 0) * parent.width)
                        height: parent.height
                        radius: 3
                        color: section.warn ? root.alert : root.accent
                    }
                }
                Label {
                    Layout.preferredWidth: 78
                    horizontalAlignment: Text.AlignRight
                    text: section.value
                    color: section.warn ? root.alert : root.dim
                }
                Kirigami.Icon {
                    Layout.preferredWidth: 14
                    Layout.preferredHeight: 14
                    source: "arrow-right-symbolic"
                    isMask: true
                    color: root.dim
                    rotation: section.open ? 90 : 0
                }
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                onClicked: panel.openSection = section.open ? "" : section.key
            }
        }

        Column {
            visible: section.open
            width: parent.width
            topPadding: 6
            bottomPadding: 10
            spacing: 4

            // Por índice: así las filas no se recrean en cada lectura
            Repeater {
                model: section.open ? section.details.length : 0

                delegate: RowLayout {
                    id: line

                    required property int index
                    readonly property var entry: section.details[index] ?? ["", ""]

                    x: 40
                    width: column.width - 52
                    spacing: 8

                    Label {
                        Layout.fillWidth: true
                        text: line.entry[0]
                        color: root.dim
                    }
                    Label {
                        Layout.maximumWidth: line.width * 0.7
                        text: line.entry[1]
                    }
                }
            }
        }
    }
}

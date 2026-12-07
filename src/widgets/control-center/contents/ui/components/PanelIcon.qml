import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami

// Indicador del panel: muestra el estado; el clic lo recibe todo el grupo salvo si es clickable
RowLayout {
    id: button

    property string icon
    property string label
    property bool badge: false
    property bool clickable: false
    signal clicked()
    // Blanco sobre el panel negro (con el color del tema salen apagados); oscuro cuando el
    // widget está abierto, sobre el resaltado de Plasma
    readonly property color tint: root.expanded ? root.accentText : "#fefefe"

    spacing: 3

    component Tinted: MultiEffect {
        brightness: 1.0
        colorization: 1.0
        colorizationColor: button.tint
    }

    // Panel Colorizer repinta con el gris del tema los Text e Icon del panel. El efecto
    // tiñe el resultado ya dibujado, así que el color se mantiene.
    Item {
        Layout.preferredWidth: Kirigami.Units.iconSizes.small
        Layout.preferredHeight: Kirigami.Units.iconSizes.small

        Kirigami.Icon {
            anchors.fill: parent
            source: button.icon
            isMask: true
            layer.enabled: true
            layer.effect: Tinted {}
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            enabled: button.clickable
            onClicked: button.clicked()
        }
        Rectangle {
            visible: button.badge
            anchors.top: parent.top
            anchors.right: parent.right
            width: 7
            height: 7
            radius: 4
            color: root.expanded ? button.tint : Kirigami.Theme.highlightColor
        }
    }
    Text {
        visible: text !== ""
        text: button.label
        color: button.tint
        font: Kirigami.Theme.smallFont
        layer.enabled: true
        layer.effect: Tinted {}
    }
}

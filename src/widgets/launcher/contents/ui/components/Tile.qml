import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// Botón de color. Con "hasMenu" muestra una flecha (o clic derecho) que abre un submenú.
Rectangle {
    id: tile

    property string icon
    property string tip
    property color accent: root.accent
    property bool checked: true
    property bool hasMenu: false

    signal clicked()
    signal menu()

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: 34
    radius: 8
    color: {
        const base = checked ? accent : root.raised;
        return area.pressed ? Qt.darker(base, 1.25) : (area.containsMouse ? Qt.lighter(base, 1.12) : base);
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: 20
        height: 20
        source: tile.icon
        isMask: true
        color: tile.checked ? root.accentText : root.dim
    }

    // Etiqueta nativa de Plasma, con un solo borde. Envuelve las áreas de clic para no taparlas
    PlasmaCore.ToolTipArea {
        anchors.fill: parent
        mainText: tile.tip
        location: Plasmoid.location

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton && tile.hasMenu) {
                    tile.menu();
                } else if (mouse.button === Qt.LeftButton) {
                    tile.clicked();
                }
            }
        }

        MouseArea {
            visible: tile.hasMenu
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 22
            onClicked: tile.menu()

            Kirigami.Icon {
                anchors.centerIn: parent
                width: 14
                height: 14
                source: "arrow-right-symbolic"
                isMask: true
                color: tile.checked ? root.accentText : root.dim
            }
        }
    }

    Accessible.role: Accessible.Button
    Accessible.name: tip
}

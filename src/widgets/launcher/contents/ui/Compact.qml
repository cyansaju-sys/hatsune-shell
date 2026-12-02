import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

// Botón del panel
MouseArea {
    id: compact

    Layout.minimumWidth: Kirigami.Units.iconSizes.smallMedium + Kirigami.Units.smallSpacing * 2
    Layout.maximumWidth: Layout.minimumWidth

    // Se recuerda al pulsar: el popup ya se cierra solo al perder el foco
    property bool wasExpanded: false
    onPressed: wasExpanded = root.expanded
    onClicked: root.expanded = !wasExpanded

    // Teñido por efecto, porque Panel Colorizer repinta los iconos del panel
    Kirigami.Icon {
        anchors.centerIn: parent
        width: Kirigami.Units.iconSizes.small
        height: width
        source: "file:///usr/share/pixmaps/archlinux-logo.svg"
        fallback: "view-app-grid-symbolic"
        isMask: true
        layer.enabled: true
        layer.effect: MultiEffect {
            brightness: 1.0
            colorization: 1.0
            colorizationColor: root.expanded ? root.accentText : "#fefefe"
        }
    }
}

import QtQuick
import QtQuick.Layouts
import "../components"

// Accesos: las apps elegidas, las herramientas y el botón para añadir más
Card {
    AppCatalog {
        id: catalog
        visible: false
    }

    GridLayout {
        columns: 4
        rowSpacing: 6
        columnSpacing: 6

        component Shortcut: Tile {
            checked: false
            colorful: true
            implicitHeight: 38
        }

        Repeater {
            model: {
                catalog.revision;
                return Array.from(root.settings.shortcuts).map(id => catalog.find(id)).filter(Boolean);
            }
            delegate: Shortcut {
                required property var modelData
                icon: modelData.icon
                tip: modelData.name
                // Clic derecho: editar los accesos
                hasContext: true
                onClicked: catalog.open(modelData.row)
                onContext: root.view = "shortcuts"
            }
        }

        Shortcut { icon: "krunner"; tip: "Buscar"; onClicked: root.launch("qdbus6 org.kde.krunner /App org.kde.krunner.App.display") }
        Shortcut { icon: "color-picker"; tip: "Selector de color"; onClicked: root.launch("sh -c 'sleep 0.4; c=$(qdbus6 --literal org.kde.KWin /ColorPicker org.kde.kwin.ColorPicker.pick | grep -oE \"[0-9]+\" | tail -1); [ -n \"$c\" ] && h=$(printf \"#%06X\" $((c & 0xFFFFFF))) && qdbus6 org.kde.plasmashell /klipper org.kde.klipper.klipper.setClipboardContents \"$h\" && notify-send \"Color copiado\" \"$h\"'") }
        Shortcut { icon: "spectacle"; tip: "Captura de región"; onClicked: root.launch("sh -c 'sleep 0.4; spectacle -r'") }
        Shortcut { icon: "media-record"; tip: "Grabar región"; onClicked: root.launch("sh -c 'sleep 0.4; spectacle -R region'") }
        Shortcut { icon: "list-add-symbolic"; colorful: false; tip: "Añadir o quitar apps"; onClicked: root.view = "shortcuts" }
    }
}

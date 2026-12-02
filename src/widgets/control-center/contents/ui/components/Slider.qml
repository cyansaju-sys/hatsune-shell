import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

// Icono + deslizador + porcentaje
RowLayout {
    id: line

    property string icon
    property color accent: root.accent
    property real from: 0
    property real to: 100
    property real value: 0
    property bool hasMenu: false

    signal moved(real value)
    signal iconClicked()
    signal menu()

    spacing: 8

    Tile {
        Layout.fillWidth: false
        Layout.preferredWidth: 26
        implicitHeight: 26
        checked: false
        icon: line.icon
        onClicked: line.iconClicked()
    }

    T.Slider {
        id: slider
        Layout.fillWidth: true
        implicitHeight: 20
        from: line.from
        to: line.to
        value: line.value
        onMoved: line.moved(value)

        background: Rectangle {
            y: (slider.height - height) / 2
            width: slider.width
            height: 8
            radius: 4
            color: root.raised

            Rectangle {
                width: Math.max(height, slider.visualPosition * parent.width)
                height: parent.height
                radius: 4
                color: line.accent
            }
        }
        handle: Rectangle {
            x: slider.visualPosition * (slider.width - width)
            y: (slider.height - height) / 2
            width: 14
            height: 14
            radius: 7
            color: root.fg
        }
    }

    Label {
        Layout.preferredWidth: 30
        horizontalAlignment: Text.AlignRight
        text: Math.round(line.to > 0 ? line.value / line.to * 100 : 0)
        color: root.dim
        font.pointSize: Kirigami.Theme.smallFont.pointSize
    }

    Tile {
        Layout.fillWidth: false
        Layout.preferredWidth: 22
        implicitHeight: 26
        checked: false
        opacity: line.hasMenu ? 1 : 0
        enabled: line.hasMenu
        icon: "arrow-right-symbolic"
        onClicked: line.menu()
    }
}

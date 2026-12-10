import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

// Barra redondeada con tirador, como las del centro de control
T.Slider {
    id: slider

    Layout.fillWidth: true
    implicitHeight: 20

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
            color: root.accent
        }
    }
    handle: Rectangle {
        x: slider.visualPosition * (slider.width - width)
        y: (slider.height - height) / 2
        width: 14
        height: 14
        radius: 7
        color: root.fg
        visible: slider.enabled
    }
}

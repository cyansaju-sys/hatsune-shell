import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.volume
import org.kde.plasma.private.brightnesscontrolplugin
import "../components"

Card {
    id: card

    readonly property var sink: PreferredDevice.sink

    ScreenBrightnessControl {
        id: control
        isSilent: true
    }

    Slider {
        visible: card.sink !== null
        Layout.fillWidth: true
        icon: card.sink?.muted ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic"
        to: PulseAudio.NormalVolume
        value: card.sink?.volume ?? 0
        hasMenu: true
        onMoved: value => {
            card.sink.muted = false;
            card.sink.volume = Math.round(value);
        }
        onIconClicked: card.sink.muted = !card.sink.muted
        onMenu: root.view = "audio"
    }

    // Un deslizador por pantalla que permita ajustar el brillo
    Repeater {
        model: control.displays

        delegate: Slider {
            required property string displayName
            required property int brightness
            required property int maxBrightness

            Layout.fillWidth: true
            icon: "brightness-high-symbolic"
            from: Math.max(1, Math.round(maxBrightness / 100))
            to: maxBrightness
            value: brightness
            onMoved: value => control.setBrightness(displayName, Math.round(value))
        }
    }
}

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.plasma.private.volume
import "../components"

ColumnLayout {
    spacing: 8

    PulseObjectFilterModel {
        id: outputs
        filterOutInactiveDevices: true
        filterVirtualDevices: true
        sourceModel: SinkModel {}
    }
    PulseObjectFilterModel {
        id: inputs
        filterOutInactiveDevices: true
        filterVirtualDevices: true
        sourceModel: SourceModel {}
    }
    PulseObjectFilterModel {
        id: apps
        filters: [{ role: "VirtualStream", value: false }]
        sourceModel: SinkInputModel {}
    }

    component Devices: Repeater {
        id: devices
        property string deviceIcon

        delegate: ListRow {
            required property var model
            readonly property var device: model.PulseObject

            Layout.fillWidth: true
            icon: devices.deviceIcon
            title: device.description || device.name
            active: device.default
            onClicked: device.default = true
        }
    }

    PC3.ScrollView {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentWidth: availableWidth

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 4

            Label { text: "Salida"; color: root.dim }
            Devices { model: outputs; deviceIcon: "audio-speakers-symbolic" }

            Label { text: "Entrada"; color: root.dim }
            Devices { model: inputs; deviceIcon: "audio-input-microphone-symbolic" }

            Label { text: "Aplicaciones"; color: root.dim }
            Label {
                visible: apps.count === 0
                text: "Nada está reproduciendo sonido"
                color: root.dim
            }
            Repeater {
                model: apps

                delegate: ColumnLayout {
                    id: app
                    required property var model
                    readonly property var stream: model.PulseObject

                    Layout.fillWidth: true
                    spacing: 0

                    Label {
                        Layout.fillWidth: true
                        text: app.stream.client?.name || app.stream.name
                    }
                    Slider {
                        Layout.fillWidth: true
                        icon: app.stream.muted ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic"
                        to: PulseAudio.NormalVolume
                        value: app.stream.volume
                        onMoved: value => app.stream.volume = Math.round(value)
                        onIconClicked: app.stream.muted = !app.stream.muted
                    }
                }
            }
        }
    }

    TextButton {
        text: "Ajustes de sonido"
        onClicked: root.openKcm("kcm_pulseaudio")
    }
}

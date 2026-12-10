import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.ksysguard.sensors as Sensors
import "../components"

// CPU, RAM y disco; solo se leen con el panel abierto
Card {
    component Stat: RowLayout {
        property string icon
        property color tint: root.accent
        property real ratio
        property string text

        spacing: 8

        Kirigami.Icon {
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            source: parent.icon
            isMask: true
            color: parent.tint
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 8
            radius: 4
            color: root.raised

            Rectangle {
                width: Math.max(height, Math.min(1, parent.parent.ratio || 0) * parent.width)
                height: parent.height
                radius: 4
                color: parent.parent.tint
            }
        }
        Label {
            Layout.preferredWidth: 96
            horizontalAlignment: Text.AlignRight
            text: parent.text
            color: parent.tint
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
    }

    // Siempre activo: la suscripción a un sensor se comparte en plasmashell y, si se
    // desactiva al cerrar el popup, congela los mismos sensores en otros widgets del panel
    component Reading: Sensors.Sensor {
        updateRateLimit: 2000
    }

    function size(bytes) {
        return KCoreAddons.Format.formatByteSize(Number(bytes) || 0, 1);
    }

    Reading { id: cpu; sensorId: "cpu/all/usage" }
    Reading { id: memUsed; sensorId: "memory/physical/used" }
    Reading { id: memTotal; sensorId: "memory/physical/total" }
    Reading { id: diskUsed; sensorId: "disk/all/used" }
    Reading { id: diskTotal; sensorId: "disk/all/total" }

    Stat {
        icon: "cpu-symbolic"
        ratio: (Number(cpu.value) || 0) / 100
        text: Math.round(Number(cpu.value) || 0) + "%"
    }
    Stat {
        icon: "memory-symbolic"
        ratio: Number(memUsed.value) / Number(memTotal.value)
        text: size(memUsed.value) + " / " + size(memTotal.value).replace(/ .*/, "")
    }
    Stat {
        icon: "drive-harddisk-symbolic"
        ratio: Number(diskUsed.value) / Number(diskTotal.value)
        text: size(diskUsed.value).replace(/ .*/, "") + " / " + size(diskTotal.value)
    }
}

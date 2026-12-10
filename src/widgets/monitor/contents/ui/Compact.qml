import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"

// Memoria y GPU en el panel, sin fondo; clic para abrir el monitor
MouseArea {
    id: compact

    Layout.minimumWidth: content.implicitWidth + 12
    Layout.maximumWidth: Layout.minimumWidth

    // Se recuerda al pulsar: el popup ya se cierra solo al perder el foco
    property bool wasExpanded: false
    onPressed: wasExpanded = root.expanded
    onClicked: root.expanded = !wasExpanded

    component Value: Label {
        font.family: Kirigami.Theme.fixedWidthFont.family
        font.pointSize: 10
        font.bold: true
        elide: Text.ElideNone
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 8

        Value {
            text: "RAM"
            color: root.accent
        }
        Value {
            text: root.gib(root.memUsed) + "/" + root.gib(root.memTotal) + "GiB"
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 14
            color: root.raised
        }
        Value {
            text: "GPU"
            color: root.accent
        }
        // Ancho fijo para que el panel no se mueva al cambiar la cifra
        Value {
            text: (Math.round(root.gpuUsage) + "%").padStart(4, " ")
        }
    }
}

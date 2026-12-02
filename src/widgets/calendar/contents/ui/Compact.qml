import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"

// Reloj del panel, sin fondo; clic para abrir el calendario
MouseArea {
    id: compact

    Layout.minimumWidth: time.implicitWidth + 12
    Layout.maximumWidth: Layout.minimumWidth

    // Se recuerda al pulsar: el popup ya se cierra solo al perder el foco
    property bool wasExpanded: false
    onPressed: wasExpanded = root.expanded
    onClicked: root.expanded = !wasExpanded

    Label {
        id: time
        anchors.centerIn: parent
        text: Qt.formatTime(root.now, "HH:mm")
        color: root.fg
        font.family: Kirigami.Theme.fixedWidthFont.family
        font.pointSize: 12
        font.bold: true
        elide: Text.ElideNone
    }
}

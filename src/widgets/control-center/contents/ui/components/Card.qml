import QtQuick
import QtQuick.Layouts

Rectangle {
    default property alias content: column.data
    property alias spacing: column.spacing

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 12
    radius: 16
    color: root.card

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 6
        spacing: 6
    }
}

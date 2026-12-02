import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3

ListView {
    id: list

    property string placeholder

    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    spacing: 4
    boundsBehavior: Flickable.StopAtBounds
    PC3.ScrollBar.vertical: PC3.ScrollBar {}

    Label {
        anchors.centerIn: parent
        visible: list.count === 0
        text: list.placeholder
        color: root.dim
    }
}

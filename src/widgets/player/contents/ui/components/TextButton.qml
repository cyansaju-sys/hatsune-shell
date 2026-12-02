import QtQuick

Rectangle {
    id: button

    property alias text: label.text
    signal clicked()

    implicitWidth: label.implicitWidth + 20
    implicitHeight: 28
    radius: height / 2
    color: area.containsMouse ? root.raised : root.card

    Label {
        id: label
        anchors.centerIn: parent
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: button.clicked()
    }
}

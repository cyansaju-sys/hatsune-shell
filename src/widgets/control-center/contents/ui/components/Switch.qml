import QtQuick

Rectangle {
    id: toggle

    property bool checked: false
    signal clicked()

    implicitWidth: 40
    implicitHeight: 22
    radius: 11
    color: checked ? root.accent : root.raised

    Rectangle {
        x: toggle.checked ? toggle.width - width - 3 : 3
        y: 3
        width: 16
        height: 16
        radius: 8
        color: root.fg
        Behavior on x { NumberAnimation { duration: 100 } }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: toggle.clicked()
    }
}

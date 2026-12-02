import QtQuick
import org.kde.kirigami as Kirigami

// Tarjeta de una app favorita: icono y nombre
Item {
    id: app

    property var icon
    property string name
    property bool current: false

    signal clicked()
    signal toggleFavorite()
    signal hovered()

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        radius: 14
        color: app.current ? root.selected : root.card
        border.width: 1
        border.color: app.current ? root.accent : root.card

        Column {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 6
            spacing: 6

            Kirigami.Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 40
                height: 40
                source: app.icon
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: app.name
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPositionChanged: app.hovered()
        onClicked: mouse => mouse.button === Qt.RightButton ? app.toggleFavorite() : app.clicked()
    }

    Accessible.role: Accessible.Button
    Accessible.name: name
}

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Fila de lista: icono, título, subtítulo y botón opcional de cerrar
Rectangle {
    id: row

    property string icon
    property string title
    property string subtitle
    property bool active: false
    property bool closable: false
    property int titleLines: 1
    // Miniatura opcional; sustituye al título
    property url picture
    readonly property bool hasPicture: picture.toString() !== "" && preview.status !== Image.Error

    signal clicked()
    signal closed()

    implicitHeight: content.implicitHeight + 14
    radius: 12
    color: active ? root.selected : (area.containsMouse ? root.raised : root.card)

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: row.clicked()
    }

    RowLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 8
        spacing: 8

        Kirigami.Icon {
            visible: row.icon !== ""
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            source: row.icon
            color: root.fg
            isMask: row.icon.endsWith("-symbolic")
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Image {
                id: preview
                visible: row.hasPicture
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(110, implicitHeight > 0 ? implicitHeight : 110)
                source: row.picture
                // limita la memoria que ocupan las capturas grandes
                sourceSize.height: 220
                fillMode: Image.PreserveAspectFit
                horizontalAlignment: Image.AlignLeft
                asynchronous: true
                cache: false
            }
            Label {
                Layout.fillWidth: true
                visible: !row.hasPicture
                text: row.title
                wrapMode: row.titleLines > 1 ? Text.Wrap : Text.NoWrap
                maximumLineCount: row.titleLines
            }
            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: row.subtitle
                color: root.dim
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
        }
        Tile {
            visible: row.closable
            Layout.fillWidth: false
            Layout.preferredWidth: 24
            implicitHeight: 24
            checked: false
            icon: "window-close-symbolic"
            onClicked: row.closed()
        }
    }
}

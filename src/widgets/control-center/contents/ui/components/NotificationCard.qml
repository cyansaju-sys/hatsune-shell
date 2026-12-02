import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Tarjeta de notificación sin bordes: línea fina de acento a la izquierda; icono, título,
// hora y cierre; debajo el texto y las acciones. La usan las emergentes y el historial.
Rectangle {
    id: card

    // Fila del modelo de NotificationManager
    required property var entry
    property color surface: root.card
    property bool critical: false
    property var actions: []
    property var labels: []
    property int bodyLines: 3

    readonly property color tint: critical ? root.alert : root.accent
    readonly property bool hovered: hover.hovered

    signal clicked()
    signal closed()
    signal action(string name)

    implicitHeight: content.implicitHeight + 24
    radius: 14
    color: surface

    HoverHandler {
        id: hover
    }
    MouseArea {
        anchors.fill: parent
        onClicked: card.clicked()
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.leftMargin: 10
        anchors.topMargin: 14
        anchors.bottomMargin: 14
        width: 3
        radius: 2
        color: card.tint
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 22
        anchors.rightMargin: 12
        spacing: 4

        RowLayout {
            spacing: 8

            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: card.entry.image || card.entry.applicationIconName || card.entry.iconName
                    || "dialog-information-symbolic"
                color: card.tint
            }
            Label {
                Layout.fillWidth: true
                text: card.entry.summary || card.entry.applicationName || ""
                color: card.tint
                font.bold: true
            }
            Label {
                readonly property var when: card.entry.updated?.getTime() ? card.entry.updated : card.entry.created
                text: when?.getTime() ? Qt.formatTime(when, "HH:mm") : ""
                color: root.dim
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            // Cerrar: discreto, se resalta al pasar el ratón
            MouseArea {
                id: close
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                hoverEnabled: true
                onClicked: card.closed()

                Rectangle {
                    anchors.fill: parent
                    radius: 11
                    color: close.containsMouse ? card.tint : root.raised

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 10
                        height: 10
                        source: "window-close-symbolic"
                        isMask: true
                        color: close.containsMouse ? root.accentText : root.dim
                    }
                }
            }
        }
        Label {
            Layout.fillWidth: true
            visible: text !== ""
            text: String(card.entry.body ?? "").replace(/<br\s*\/?>/g, "\n").replace(/<[^>]*>/g, "").trim()
            wrapMode: Text.Wrap
            maximumLineCount: card.bodyLines
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        // Nombre de la app, si el título es otra cosa
        Label {
            Layout.fillWidth: true
            visible: text !== "" && text !== card.entry.summary
            text: card.entry.applicationName ?? ""
            color: root.dim
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        RowLayout {
            visible: card.actions.length > 0
            Layout.topMargin: 4

            Repeater {
                model: card.actions

                delegate: TextButton {
                    required property int index
                    required property string modelData

                    Layout.fillWidth: true
                    color: root.raised
                    text: card.labels[index] ?? ""
                    onClicked: card.action(modelData)
                }
            }
        }
    }
}

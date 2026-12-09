import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.pipewire as PipeWire
import org.kde.plasma.components as PlasmaComponents
import org.kde.taskmanager as TaskManager

// Miniaturas en vivo de las ventanas de una app, dentro del tooltip. Clic para activarla.
Item {
    id: preview

    required property var tasks
    required property int row
    required property var task
    // Solo se capturan las ventanas mientras el tooltip está a la vista
    property bool shown: false

    signal picked()

    readonly property var windows: task.WinIdList ?? []
    readonly property bool isGroup: task.IsGroupParent === true

    implicitWidth: grid.implicitWidth + Kirigami.Units.largeSpacing * 2
    implicitHeight: grid.implicitHeight + Kirigami.Units.largeSpacing * 2

    function indexOf(i) {
        return isGroup ? tasks.makeModelIndex(row, i) : tasks.makeModelIndex(row);
    }

    Grid {
        id: grid
        anchors.centerIn: parent
        columns: Math.min(4, preview.windows.length)
        spacing: Kirigami.Units.largeSpacing

        Repeater {
            model: preview.shown ? preview.windows : []

            delegate: Column {
                id: window

                required property int index
                required property var modelData

                width: Kirigami.Units.gridUnit * 12
                spacing: Kirigami.Units.smallSpacing

                Item {
                    width: parent.width
                    height: title.implicitHeight > close.height ? title.implicitHeight : close.height

                    PlasmaComponents.Label {
                        id: title
                        anchors.left: parent.left
                        anchors.right: close.left
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: (preview.isGroup
                            ? preview.tasks.data(preview.indexOf(window.index), Qt.DisplayRole)
                            : preview.task.display) ?? ""
                    }

                    PlasmaComponents.ToolButton {
                        id: close
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        icon.name: "window-close"
                        Accessible.name: "Cerrar"
                        onClicked: preview.tasks.requestClose(preview.indexOf(window.index))
                    }
                }

                Rectangle {
                    width: parent.width
                    height: Math.round(width * 9 / 16)
                    radius: Kirigami.Units.cornerRadius
                    color: "transparent"
                    border.width: 2
                    border.color: area.containsMouse ? Kirigami.Theme.highlightColor : "transparent"

                    // El icono se queda si no hay imagen, como en algunas ventanas minimizadas
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: Kirigami.Units.iconSizes.huge
                        height: width
                        source: preview.task.decoration
                        visible: !stream.ready
                    }

                    TaskManager.ScreencastingRequest {
                        id: request
                        uuid: String(window.modelData)
                    }
                    PipeWire.PipeWireSourceItem {
                        id: stream
                        anchors.fill: parent
                        anchors.margins: 3
                        nodeId: request.nodeId
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            preview.tasks.requestActivate(preview.indexOf(window.index));
                            preview.picked();
                        }
                    }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager
import org.kde.plasma.private.mpris as Mpris
import "components"

PlasmoidItem {
    id: root

    // Mismos colores que los demás widgets: el acento del esquema
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.View

    // Panel Colorizer cambia el color de texto del tema de la raíz al desplegar el widget,
    // y llegaba al popup. Los colores se leen de este elemento, que no toca
    Item {
        id: scheme
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.View
    }

    readonly property color fg: scheme.Kirigami.Theme.textColor
    readonly property color accent: scheme.Kirigami.Theme.highlightColor
    readonly property color alert: scheme.Kirigami.Theme.negativeTextColor

    // Icono bajo el ratón, para agrandar también a sus vecinos; -1 si no hay ninguno
    property int hovered: -1
    readonly property int iconSize: Math.round(Math.min(height, 64) * 0.75)

    // Kirigami.Icon no se entera de que cambia el tema de iconos: se vigila y se recargan
    property string iconTheme: ""
    property bool reloadIcons: false

    onIconThemeChanged: {
        reloadIcons = true;
        Qt.callLater(() => reloadIcons = false);
    }

    P5Support.DataSource {
        id: themeProbe
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            const theme = String(data.stdout).trim();
            if (theme !== "") {
                root.iconTheme = theme;
            }
        }
    }

    Timer {
        interval: 10000
        repeat: true
        running: true
        triggeredOnStart: true
        // El comentario hace única la fuente: el motor ignora una ya conectada
        onTriggered: themeProbe.connectSource("kreadconfig6 --group Icons --key Theme # " + Date.now())
    }

    // Al pasar de un icono a otro no se suelta el realce: evita el rebote de los vecinos
    Timer {
        id: leave
        interval: 80
        onTriggered: root.hovered = -1
    }

    readonly property alias tasksModel: tasks
    readonly property alias desktopInfo: desktops

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    // Todo el grosor del panel, sin los márgenes del tema
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    // Las apps fijadas pueden cambiar desde fuera, como al instalarlo con panel.js
    Connections {
        target: Plasmoid.configuration
        function onLaunchersChanged() {
            tasks.launcherList = Plasmoid.configuration.launchers;
        }
    }

    TaskManager.VirtualDesktopInfo {
        id: desktops
    }
    TaskManager.ActivityInfo {
        id: activities
    }

    TaskManager.TasksModel {
        id: tasks
        virtualDesktop: desktops.currentDesktop
        activity: activities.currentActivity
        filterByVirtualDesktop: true
        filterByActivity: true
        groupMode: TaskManager.TasksModel.GroupApplications
        sortMode: TaskManager.TasksModel.SortManual
        separateLaunchers: false
        launchInPlace: true

        onLauncherListChanged: Plasmoid.configuration.launchers = launcherList
        Component.onCompleted: launcherList = Plasmoid.configuration.launchers
    }

    // Activa la ventana o la minimiza si ya estaba activa; en un grupo, pasa a la siguiente
    function activate(row, task) {
        const index = tasks.makeModelIndex(row);
        if (task.IsGroupParent) {
            let active = -1;
            for (let i = 0; i < task.ChildCount; i++) {
                if (tasks.data(tasks.makeModelIndex(row, i), TaskManager.AbstractTasksModel.IsActive)) {
                    active = i;
                }
            }
            tasks.requestActivate(tasks.makeModelIndex(row, (active + 1) % task.ChildCount));
        } else if (task.IsWindow && task.IsActive) {
            tasks.requestToggleMinimized(index);
        } else {
            tasks.requestActivate(index);
        }
    }

    Mpris.Mpris2Model {
        id: mpris
    }

    TaskMenu {
        id: menu
        tasks: root.tasksModel
        desktops: root.desktopInfo
        players: mpris
    }

    fullRepresentation: Item {
        Layout.minimumWidth: icons.implicitWidth
        Layout.preferredWidth: icons.implicitWidth
        Layout.maximumWidth: icons.implicitWidth

        Row {
            id: icons
            anchors.centerIn: parent
            height: parent.height

            Repeater {
                model: tasks

                delegate: PlasmaCore.ToolTipArea {
                    id: task

                    required property int index
                    required property var model

                    readonly property bool running: model.IsWindow || model.IsGroupParent
                    // 0 bajo el ratón, 1 al lado, 2 lejos
                    readonly property int distance: root.hovered < 0 ? 2 : Math.min(2, Math.abs(index - root.hovered))

                    width: root.iconSize + 6
                    height: icons.height
                    // Etiqueta nativa de Plasma: sale fuera del panel y con un solo borde
                    mainText: model.display ?? ""
                    location: Plasmoid.location
                    // Con ventanas abiertas, miniaturas en vez de la etiqueta
                    mainItem: running ? preview : null
                    interactive: running
                    onToolTipVisibleChanged: visible => preview.shown = visible

                    property Item windowPreview: WindowPreview {
                        id: preview
                        tasks: root.tasksModel
                        row: task.index
                        task: task.model
                        onPicked: task.hideImmediately()
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

                        onEntered: {
                            leave.stop();
                            root.hovered = task.index;
                        }
                        onExited: if (root.hovered === task.index) leave.restart()
                        onClicked: mouse => {
                            task.hideImmediately();
                            if (mouse.button === Qt.RightButton) {
                                menu.show(task, task.index, task.model);
                            } else if (mouse.button === Qt.MiddleButton) {
                                tasks.requestNewInstance(tasks.makeModelIndex(task.index));
                            } else {
                                root.activate(task.index, task.model);
                            }
                        }
                    }

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: root.iconSize
                        height: width
                        source: root.reloadIcons ? "" : task.model.decoration
                        // Si no, baja al tamaño estándar inferior (22, 32…) y deja mucho hueco
                        roundToIconSize: false
                        smooth: true
                        transformOrigin: Item.Bottom
                        scale: area.pressed ? 1 : [1.25, 1.1, 1][task.distance]

                        Behavior on scale {
                            NumberAnimation { duration: 110; easing.type: Easing.OutQuad }
                        }
                    }

                    // Punto si está abierta; barra con el acento si es la ventana activa
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: task.running
                        width: task.model.IsActive ? 14 : 4
                        height: 3
                        radius: 1.5
                        color: task.model.IsDemandingAttention ? root.alert : (task.model.IsActive ? root.accent : root.fg)

                        Behavior on width {
                            NumberAnimation { duration: 140 }
                        }
                    }

                    Accessible.role: Accessible.Button
                    Accessible.name: model.display ?? ""
                }
            }
        }
    }
}

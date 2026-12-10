import QtQuick

// Entrada suave al abrir el popup: el contenido aparece creciendo un poco. El fondo no se anima
Connections {
    id: appear

    property list<Item> items

    property ParallelAnimation animation: ParallelAnimation {
        NumberAnimation { targets: appear.items; property: "scale"; from: 0.94; to: 1; duration: 220; easing.type: Easing.OutCubic }
        NumberAnimation { targets: appear.items; property: "opacity"; from: 0; to: 1; duration: 180 }
    }

    target: root
    function onExpandedChanged() {
        if (root.expanded) {
            animation.restart();
        }
    }
    Component.onCompleted: animation.restart()
}

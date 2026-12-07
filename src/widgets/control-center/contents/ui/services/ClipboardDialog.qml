import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.components as PC3
import org.kde.plasma.private.clipboard as Klipper
import "../components"

// Historial del portapapeles en un diálogo con las tarjetas de las notificaciones. Lo coloca
// junto al cursor el script de KWin hatsune-clipboard, que lo reconoce por el título.
Item {
    id: service

    function toggle() {
        if (dialog.visible) {
            dialog.visible = false;
        } else {
            opening.restart();
        }
    }

    // Tras el atajo Plasma activa el panel: abrir enseguida le dejaría quitar el foco al diálogo
    Timer {
        id: opening
        interval: 150
        onTriggered: dialog.visible = true
    }

    // Se elige desde aquí: moveToTop destruye la tarjeta que recibió el clic
    function pick(uuid) {
        dialog.visible = false;
        history.moveToTop(uuid);
    }

    Timer {
        id: grace
        interval: 700
    }

    Klipper.HistoryModel {
        id: history
    }

    // Lo que coincide con la búsqueda, sin distinguir mayúsculas
    KItemModels.KSortFilterProxyModel {
        id: matches
        sourceModel: history
        filterRoleName: "display"
        filterCaseSensitivity: Qt.CaseInsensitive
        filterString: search.text
    }

    Window {
        id: dialog

        title: "Hatsune Portapapeles"
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        color: "transparent"
        width: 360
        height: 480

        // Se cierra al perder el foco, no antes de haberlo tenido ni recién abierto: entonces
        // el script de KWin se lo devuelve
        property bool wasActive: false
        onActiveChanged: {
            if (active) {
                wasActive = true;
            } else if (wasActive && !grace.running) {
                visible = false;
            }
        }
        onVisibleChanged: {
            wasActive = false;
            if (visible) {
                grace.restart();
                search.text = "";
                list.currentIndex = 0;
                list.positionViewAtBeginning();
                search.forceActiveFocus();
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 18
            color: root.bg

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                // Siempre con el foco. ↑ ↓ para elegir, Enter para copiar; Supr borra la entrada
                // y Esc cierra, o primero vacía la búsqueda si hay texto
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 32
                    radius: 16
                    color: root.card

                    TextInput {
                        id: search
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        focus: true
                        color: root.fg
                        selectionColor: root.accent
                        selectedTextColor: root.accentText
                        onTextChanged: list.currentIndex = 0

                        Keys.onUpPressed: list.decrementCurrentIndex()
                        Keys.onDownPressed: list.incrementCurrentIndex()
                        Keys.onReturnPressed: list.currentItem?.clicked()
                        Keys.onEnterPressed: list.currentItem?.clicked()
                        Keys.onDeletePressed: event => {
                            if (text === "") {
                                list.currentItem?.closed();
                            } else {
                                event.accepted = false;
                            }
                        }
                        Keys.onEscapePressed: {
                            if (text === "") {
                                dialog.visible = false;
                            } else {
                                text = "";
                            }
                        }

                        Label {
                            anchors.fill: parent
                            visible: search.text === ""
                            text: "Buscar…"
                            color: root.dim
                        }
                    }
                }

                List {
                    id: list
                    spacing: 8
                    model: matches
                    placeholder: search.text === "" ? "Portapapeles vacío" : "Sin resultados"

                    delegate: NotificationCard {
                        required property int index
                        required property var uuid
                        required property var model
                        readonly property bool isImage: (model.imageSize?.width ?? 0) > 0
                        // Un archivo de imagen copiado desde el gestor de archivos también se previsualiza
                        readonly property string imageFile: {
                            const first = String(model.display ?? "").split(/[\n ](?=file:|\/)/)[0].trim();
                            if (!/^(file:\/\/|\/).*\.(png|jpe?g|gif|webp|bmp|svg)$/i.test(first)) {
                                return "";
                            }
                            return first.startsWith("/") ? "file://" + encodeURI(first).replace(/#/g, "%23") : first;
                        }
                        readonly property string content: {
                            const text = String(model.display ?? "").slice(0, 300).trim();
                            return text.startsWith("▨") ? "" : text;
                        }

                        width: ListView.view.width
                        surface: ListView.isCurrentItem ? root.selected : root.card
                        plain: true
                        picture: isImage ? model.decoration : imageFile
                        entry: ({
                            summary: isImage || imageFile ? "Imagen" : /^https?:\/\/\S+$/.test(content) ? "Enlace" : "Texto",
                            body: isImage ? model.imageSize.width + " × " + model.imageSize.height
                                : imageFile ? decodeURIComponent(imageFile.split("/").pop()) : content,
                            iconName: isImage || imageFile ? "image-x-generic-symbolic" : "klipper-symbolic"
                        })
                        onClicked: service.pick(uuid)
                        onClosed: history.remove(uuid)
                    }
                }

                TextButton {
                    text: "Vaciar historial"
                    onClicked: history.clearHistory()
                }
            }
        }
    }
}

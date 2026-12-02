import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.clipboard as Klipper
import "../components"

ColumnLayout {
    spacing: 8

    Klipper.HistoryModel {
        id: history
    }

    // Teclado: ↑ ↓ para elegir y Enter para copiar
    List {
        id: list
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onReturnPressed: currentItem?.clicked()
        Keys.onEnterPressed: currentItem?.clicked()
        model: history
        placeholder: "Portapapeles vacío"

        delegate: ListRow {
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

            width: ListView.view.width
            active: ListView.isCurrentItem
            titleLines: 2
            picture: isImage ? model.decoration : imageFile
            subtitle: !hasPicture ? ""
                : isImage ? model.imageSize.width + " × " + model.imageSize.height
                : decodeURIComponent(imageFile.split("/").pop())
            title: {
                if (isImage) {
                    return "Imagen";
                }
                const text = String(model.display ?? "").slice(0, 300).replace(/\s+/g, " ").trim();
                return text !== "" && !text.startsWith("▨") ? text : "Imagen";
            }
            closable: true
            onClosed: history.remove(uuid)
            onClicked: {
                history.moveToTop(uuid);
                root.expanded = false;
            }
        }
    }

    TextButton {
        text: "Vaciar historial"
        onClicked: history.clearHistory()
    }
}

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager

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
    // Botones propios: responder en apps de mensajes y abrir la web de origen
    property bool message: false
    property bool web: false
    // La app admite escribir la respuesta aquí; si no, "Responder" la abre
    property bool canType: false
    property bool replying: false
    property bool closable: true
    // Texto tal cual, sin interpretar etiquetas (portapapeles), y miniatura opcional
    property bool plain: false
    property url picture

    // Fila de un trabajo (descarga, instalación, copia) o null si es una notificación normal
    property var job: null
    readonly property bool running: job !== null && job.jobState !== NotificationManager.Notifications.JobStateStopped
    readonly property bool paused: job !== null && job.jobState === NotificationManager.Notifications.JobStateSuspended
    readonly property var shown: job === null ? entry : Object.assign({
        applicationName: job.applicationName,
        applicationIconName: job.applicationIconName,
        iconName: job.iconName,
        created: job.created,
        updated: job.updated
    }, root.store?.jobInfo(job.summary, job.body, job.jobState, job.jobError, job.jobDetails))
    readonly property var buttons: {
        if (job === null) {
            return actions.map((name, i) => ({ name: name, label: labels[i] ?? "" }));
        }
        const list = [];
        if (running && job.suspendable) {
            list.push(paused ? { name: "resume", label: "Reanudar" } : { name: "pause", label: "Pausar" });
        }
        if (running && job.killable) {
            list.push({ name: "cancel", label: "Cancelar" });
        }
        return list;
    }

    // Pausar, reanudar o cancelar el trabajo en su modelo
    function control(model, index, name) {
        if (name === "pause") {
            model.suspendJob(index);
        } else if (name === "resume") {
            model.resumeJob(index);
        } else if (name === "cancel") {
            model.killJob(index);
        }
    }

    readonly property color tint: critical ? root.alert : root.accent
    readonly property bool hovered: hover.hovered

    signal clicked()
    signal closed()
    signal action(string name)
    signal openRequested()
    signal reply(string text)

    function send() {
        const text = input.text.trim();
        if (text === "") {
            return;
        }
        replying = false;
        input.text = "";
        // Lo último: responder puede destruir esta tarjeta
        reply(text);
    }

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
                source: card.shown.image || card.shown.applicationIconName || card.shown.iconName
                    || "dialog-information-symbolic"
                color: card.tint
            }
            Label {
                Layout.fillWidth: true
                text: card.shown.summary || card.shown.applicationName || ""
                color: card.tint
                font.bold: true
            }
            Label {
                readonly property var when: card.shown.updated?.getTime() ? card.shown.updated : card.shown.created
                text: when?.getTime() ? Qt.formatTime(when, "HH:mm") : ""
                color: root.dim
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            // Cerrar: discreto, se resalta al pasar el ratón
            MouseArea {
                id: close
                visible: card.closable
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
            text: card.plain ? String(card.shown.body ?? "")
                : String(card.shown.body ?? "").replace(/<br\s*\/?>/g, "\n").replace(/<[^>]*>/g, "").trim()
            wrapMode: Text.Wrap
            maximumLineCount: card.bodyLines
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        RowLayout {
            visible: card.running
            Layout.topMargin: 4
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 6
                radius: 3
                color: root.raised

                Rectangle {
                    width: parent.width * Math.min(100, card.job?.percentage ?? 0) / 100
                    height: parent.height
                    radius: 3
                    color: card.paused ? root.dim : card.tint
                }
            }
            Label {
                text: card.paused ? "En pausa" : (card.job?.percentage ?? 0) + " %"
                color: root.dim
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
        }
        Image {
            visible: card.picture.toString() !== "" && status !== Image.Error
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(110, implicitHeight > 0 ? implicitHeight : 110)
            source: card.picture
            // limita la memoria que ocupan las capturas grandes
            sourceSize.height: 220
            fillMode: Image.PreserveAspectFit
            horizontalAlignment: Image.AlignLeft
            asynchronous: true
            cache: false
        }
        // Nombre de la app, si el título es otra cosa
        Label {
            Layout.fillWidth: true
            visible: text !== "" && text !== card.shown.summary
            text: card.shown.applicationName ?? ""
            color: root.dim
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        RowLayout {
            visible: card.buttons.length > 0 || card.message || card.web || card.canType
            Layout.topMargin: 4

            TextButton {
                visible: (card.message || card.canType) && !card.replying
                Layout.fillWidth: true
                color: root.raised
                text: "Responder"
                onClicked: {
                    if (card.canType) {
                        card.replying = true;
                        input.forceActiveFocus();
                    } else {
                        card.openRequested();
                    }
                }
            }
            TextButton {
                visible: card.web && !card.replying
                Layout.fillWidth: true
                color: root.raised
                text: "Abrir web"
                onClicked: card.openRequested()
            }

            Repeater {
                model: card.buttons

                delegate: TextButton {
                    required property var modelData

                    visible: !card.replying
                    Layout.fillWidth: true
                    color: root.raised
                    text: modelData.label
                    onClicked: card.action(modelData.name)
                }
            }
        }
        RowLayout {
            visible: card.replying
            Layout.topMargin: 4

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 28
                radius: 14
                color: root.raised

                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: root.fg
                    selectionColor: card.tint
                    selectedTextColor: root.accentText
                    onAccepted: card.send()
                    Keys.onEscapePressed: event => {
                        card.replying = false;
                        event.accepted = true;
                    }
                }
            }
            TextButton {
                text: "Enviar"
                color: root.raised
                onClicked: card.send()
            }
        }
    }
}

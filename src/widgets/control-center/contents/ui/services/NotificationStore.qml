import QtQuick
import QtCore
import org.kde.notificationmanager as NotificationManager

// Historial de notificaciones guardado en disco: Plasma solo lo tiene en memoria. Una entrada
// se queda hasta que se borra aquí, aunque la app la retire o se reinicie el equipo.
Item {
    id: store

    readonly property int limit: 100
    // Filas de la lista (más nuevas primero). Los datos van aparte para que una notificación
    // nueva no recree las demás filas, que podrían tener una respuesta a medio escribir
    readonly property ListModel entries: ListModel {}
    property var records: ({})
    // Borradas en esta sesión: que no vuelvan a entrar desde el modelo de Plasma
    property var dismissed: ({})
    property bool ready: false

    readonly property url file: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/hatsune/notifications.ini"

    Settings {
        id: disk
        location: store.file
        category: "history"
        property string items: "[]"
    }

    NotificationManager.Notifications {
        id: live
        showExpired: true
        showDismissed: true
        showJobs: true
        sortMode: NotificationManager.Notifications.SortByDate
        groupMode: NotificationManager.Notifications.GroupDisabled
        // Aplazado para que "rows" ya tenga la fila nueva
        onRowsInserted: Qt.callLater(store.sync)
        onDataChanged: Qt.callLater(store.sync)
    }

    // Los detalles de un trabajo se leen como propiedad, nunca con data(): el objeto que devuelve
    // un método pasa a ser de JavaScript, su recolector lo destruye y plasmashell se cae
    Instantiator {
        id: rows
        model: live
        delegate: QtObject {
            required property var model
            readonly property var details: model.jobDetails
        }
    }

    Component.onCompleted: {
        // Son mensajes en texto plano: solo los puede leer el usuario
        const path = decodeURIComponent(String(file).replace(/^file:\/\//, ""));
        const quoted = "'" + path.replace(/'/g, "'\\''") + "'";
        root.run("sh -c 'umask 077; mkdir -p \"${1%/*}\" && touch \"$1\" && chmod 600 \"$1\"' sh " + quoted);

        let saved = [];
        try {
            saved = JSON.parse(disk.items);
        } catch (error) {
            console.warn("Historial de notificaciones ilegible:", error);
        }
        for (const record of saved) {
            records[record.key] = record;
            entries.append({ key: record.key, revision: 0 });
        }
        ready = true;
        sync();
    }

    function value(index, role) {
        // El índice puede ser de otro modelo, como el de las ventanas emergentes, o no ser válido
        return index.model?.data(index, NotificationManager.Notifications[role]);
    }

    function keyOf(index) {
        return value(index, "IdRole") + "-" + (value(index, "CreatedRole")?.getTime() ?? 0);
    }

    // Índice en el modelo de Plasma, o null si ya solo está guardada
    function liveIndex(key) {
        for (let i = 0; i < live.count; ++i) {
            const index = live.index(i, 0);
            if (keyOf(index) === key) {
                return index;
            }
        }
        return null;
    }

    function position(key) {
        for (let i = 0; i < entries.count; ++i) {
            if (entries.get(i).key === key) {
                return i;
            }
        }
        return -1;
    }

    function isRunningJob(index) {
        return value(index, "TypeRole") === NotificationManager.Notifications.JobType
            && value(index, "JobStateRole") !== NotificationManager.Notifications.JobStateStopped;
    }

    // Título, texto y carpeta de destino de un trabajo
    function jobInfo(summary, body, state, error, details) {
        const name = path => decodeURIComponent(String(path ?? "").replace(/\/+$/, "").split("/").pop());
        const dest = String(details?.effectiveDestUrl ?? "") || String(details?.destUrl ?? "");
        const running = state !== NotificationManager.Notifications.JobStateStopped;
        // El texto de Plasma ya suele nombrar el destino
        const lines = [body || name(dest) || name(details?.descriptionValue2 || details?.descriptionValue1)];
        if (running && details?.speed > 0) {
            lines.push(Qt.locale().formattedDataSize(details.speed) + "/s");
        }
        return {
            summary: summary + (running ? "" : error ? " (falló)" : " (terminado)"),
            body: lines.filter(line => line).join("\n"),
            folder: dest.startsWith("file://") ? dest.replace(/\/[^\/]*\/?$/, "/") : ""
        };
    }

    function read(index, jobDetails) {
        const text = role => String(value(index, role) ?? "");
        const record = {
            key: keyOf(index),
            summary: text("SummaryRole"),
            body: text("BodyRole"),
            applicationName: text("ApplicationNameRole"),
            applicationIconName: text("ApplicationIconNameRole"),
            iconName: text("IconNameRole"),
            desktopEntry: text("DesktopEntryRole"),
            originName: text("OriginNameRole"),
            category: text("CategoryRole"),
            created: value(index, "CreatedRole")?.getTime() ?? Date.now(),
            updated: value(index, "UpdatedRole")?.getTime() || 0
        };
        if (value(index, "TypeRole") === NotificationManager.Notifications.JobType) {
            Object.assign(record, jobInfo(record.summary, record.body, value(index, "JobStateRole"),
                value(index, "JobErrorRole"), jobDetails));
            record.url = "";
        } else {
            record.url = webUrl(record);
        }
        return record;
    }

    function sync() {
        if (!ready) {
            return;
        }
        let changed = false;
        // De la más antigua a la más nueva, porque cada una entra arriba
        const found = [];
        for (let i = 0; i < live.count; ++i) {
            const index = live.index(i, 0);
            // Los trabajos en curso no se guardan: entran al historial cuando terminan
            if (!value(index, "TransientRole") && !isRunningJob(index)) {
                found.push(read(index, rows.objectAt(i)?.details));
            }
        }
        found.sort((a, b) => a.created - b.created);

        for (const record of found) {
            const key = record.key;
            const old = records[key];
            if (dismissed[key] || (old && JSON.stringify(old) === JSON.stringify(record))) {
                continue;
            }
            records[key] = record;
            const row = position(key);
            if (row < 0) {
                entries.insert(0, { key: key, revision: 0 });
            } else {
                entries.setProperty(row, "revision", entries.get(row).revision + 1);
            }
            changed = true;
        }
        while (entries.count > limit) {
            delete records[entries.get(entries.count - 1).key];
            entries.remove(entries.count - 1);
        }
        if (changed) {
            save();
        }
    }

    function save() {
        const list = [];
        for (let i = 0; i < entries.count; ++i) {
            list.push(records[entries.get(i).key]);
        }
        disk.items = JSON.stringify(list);
        disk.sync();
    }

    // Datos para NotificationCard
    function entry(key) {
        const record = records[key] ?? {};
        const index = liveIndex(key);
        return Object.assign({}, record, {
            created: new Date(record.created ?? 0),
            updated: new Date(record.updated ?? 0),
            // La foto del remitente solo existe mientras Plasma conserva la notificación
            image: index ? value(index, "ImageRole") : undefined
        });
    }

    function remove(key) {
        dismissed[key] = true;
        const index = liveIndex(key);
        if (index) {
            live.close(index);
        }
        const row = position(key);
        if (row >= 0) {
            entries.remove(row);
        }
        delete records[key];
        save();
    }

    function clear() {
        for (let i = entries.count - 1; i >= 0; --i) {
            dismissed[entries.get(i).key] = true;
        }
        for (let i = live.count - 1; i >= 0; --i) {
            const index = live.index(i, 0);
            // Borrar el historial no quita las descargas en curso
            if (!isRunningJob(index)) {
                dismissed[keyOf(index)] = true;
                live.close(index);
            }
        }
        live.clear(NotificationManager.Notifications.ClearExpired);
        entries.clear();
        records = {};
        save();
    }

    function markRead() {
        live.lastRead = new Date();
    }

    // Web de origen. El enlace del texto solo se acepta de un navegador y si va al principio,
    // que es donde Chrome pone el sitio: así un mensaje no decide qué página se abre
    function webUrl(record) {
        if (!/chrom|firefox|brave|vivaldi|edge|opera|zen/i.test(record.desktopEntry + " " + record.applicationName)) {
            return "";
        }
        // Plasma envuelve el texto en <?xml …?><html>
        const body = record.body.replace(/^\s*(<\?xml[^>]*>)?\s*(<html>)?/i, "");
        const link = body.match(/^\s*<a\s[^>]*href="(https?:\/\/[^"]+)"/i);
        if (link) {
            return link[1].replace(/&amp;/g, "&");
        }
        const origin = record.originName.trim();
        if (/^https?:\/\/\S+$/i.test(origin)) {
            return origin;
        }
        return /^([\w-]+\.)+[a-z]{2,}(:\d+)?$/i.test(origin) ? "https://" + origin : "";
    }

    function isMessage(record) {
        return String(record.category).startsWith("im")
            || /telegram|discord|karere|whatsapp|signal|element|slack|teams|messenger/i
                .test([record.desktopEntry, record.applicationName, record.url].join(" "));
    }

    function canType(key) {
        const index = liveIndex(key);
        return index !== null && value(index, "HasReplyActionRole") === true;
    }

    function reply(key, text) {
        const index = liveIndex(key);
        if (index) {
            live.reply(index, text, NotificationManager.Notifications.None);
        }
    }

    // Lleva a la conversación: la acción de la propia app si sigue viva (en un navegador, su
    // pestaña); si no, la web de origen o la app
    function open(key) {
        const record = records[key];
        if (!record) {
            return;
        }
        const index = liveIndex(key);
        if (index && value(index, "HasDefaultActionRole")) {
            live.invokeDefaultAction(index);
        } else if (record.folder) {
            // La carpeta y no el archivo: un clic no debe ejecutar lo descargado
            Qt.openUrlExternally(record.folder);
        } else if (record.url) {
            Qt.openUrlExternally(record.url);
        } else if (/^[\w.-]+$/.test(record.desktopEntry)) {
            // El nombre lo manda la app: solo se pasa a la terminal si es un identificador
            root.run("kstart --application " + record.desktopEntry);
        } else {
            return;
        }
        root.expanded = false;
    }
}

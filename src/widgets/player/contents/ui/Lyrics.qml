import QtQuick
import org.kde.kirigami as Kirigami
import "components"

// Letra de la canción desde lrclib.net. Solo se consulta mientras está a la vista y solo se
// envían el artista y el título; el resultado se guarda en memoria.
Item {
    id: lyrics

    property string artist
    property string track
    property real length: 0     // microsegundos
    property real position: 0   // microsegundos
    property bool seekable: false

    signal seek(real position)

    property var lines: []      // { time (µs, -1 si no está sincronizada), text }
    property string message
    property var cache: ({})
    property var request: null

    readonly property bool synced: lines.length > 0 && lines[0].time >= 0
    readonly property int current: {
        let index = -1;
        for (let i = 0; synced && i < lines.length && lines[i].time <= position + 300000; i++) {
            index = i;
        }
        return index;
    }

    onArtistChanged: pending.restart()
    onTrackChanged: pending.restart()
    onVisibleChanged: pending.restart()

    // MPRIS actualiza artista y título por separado: se espera a tener los dos
    Timer {
        id: pending
        interval: 300
        onTriggered: lyrics.load()
    }

    function load() {
        if (!visible) {
            return;
        }
        if (request) {
            request.onreadystatechange = null;
            request.abort();
            request = null;
        }
        lines = [];
        if (!track) {
            message = "Nada reproduciéndose";
            return;
        }
        const key = artist + "\n" + track;
        if (cache[key]) {
            show(cache[key]);
            return;
        }
        message = "Buscando letra…";
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) {
                return;
            }
            request = null;
            let results;
            try {
                results = xhr.status === 200 ? JSON.parse(xhr.responseText) : null;
            } catch (error) {
                results = null;
            }
            if (!Array.isArray(results)) {
                message = "No se pudo cargar la letra";
                return;
            }
            cache[key] = pick(results);
            show(cache[key]);
        };
        xhr.timeout = 10000;
        xhr.open("GET", "https://lrclib.net/api/search?artist_name=" + encodeURIComponent(artist)
            + "&track_name=" + encodeURIComponent(track));
        request = xhr;
        xhr.send();
    }

    // La versión cuya duración más se parece; la sincronizada solo si la duración cuadra
    function pick(results) {
        const seconds = length / 1000000;
        const distance = r => seconds > 0 ? Math.abs((r.duration || 0) - seconds) : 0;
        const sorted = results.slice().sort((a, b) => distance(a) - distance(b));
        const timed = sorted.find(r => r.syncedLyrics && distance(r) <= 3);
        if (timed) {
            return parse(timed.syncedLyrics);
        }
        const plain = sorted.find(r => r.plainLyrics);
        return plain ? plain.plainLyrics.split("\n").map(text => ({ time: -1, text: text })) : [];
    }

    // Formato LRC: [mm:ss.xx] texto
    function parse(lrc) {
        const result = [];
        for (const row of lrc.split("\n")) {
            const match = row.match(/^\[(\d+):(\d+(?:\.\d+)?)\](.*)$/);
            if (match) {
                result.push({ time: (Number(match[1]) * 60 + Number(match[2])) * 1000000, text: match[3].trim() || "♪" });
            }
        }
        return result;
    }

    function show(found) {
        lines = found;
        message = found.length ? "" : "No hay letra para esta canción";
        // Al cambiar el modelo la lista reinicia su índice: se vuelve a enlazar
        list.currentIndex = Qt.binding(() => lyrics.current);
    }

    Label {
        anchors.fill: parent
        anchors.margins: 12
        visible: lyrics.lines.length === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: lyrics.message
        color: root.dim
    }

    ListView {
        id: list
        anchors.fill: parent
        anchors.margins: 10
        clip: true
        spacing: 6
        model: lyrics.lines
        // La línea actual se mantiene en el centro
        currentIndex: lyrics.current
        preferredHighlightBegin: height / 2 - 20
        preferredHighlightEnd: height / 2 + 20
        highlightRangeMode: lyrics.synced ? ListView.ApplyRange : ListView.NoHighlightRange
        highlightMoveDuration: 300

        delegate: Label {
            required property int index
            required property var modelData
            readonly property bool active: index === lyrics.current

            width: ListView.view.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: modelData.text
            color: active ? root.accent : (lyrics.synced ? root.dim : root.fg)
            font.bold: active

            // Clic en una línea sincronizada: saltar ahí
            MouseArea {
                anchors.fill: parent
                enabled: lyrics.synced && lyrics.seekable
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: lyrics.seek(parent.modelData.time)
            }
        }
    }
}

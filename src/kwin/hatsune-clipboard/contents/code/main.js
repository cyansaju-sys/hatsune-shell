// El diálogo del portapapeles lo pinta el centro de control, pero en Wayland solo KWin sabe
// dónde está el cursor: aquí se coloca bajo él, sin salirse de la pantalla, y se activa.
const TITLE = "Hatsune Portapapeles";
// El cursor queda dentro del diálogo: con "el foco sigue al ratón", en el borde un leve
// movimiento le quitaba el foco y se cerraba
const INSET = 40;
// Recién abierto, la app de debajo a veces recupera el foco: durante este rato se le devuelve
// al diálogo. El mismo margen usa ClipboardDialog.qml para no cerrarse
const GRACE = 700;
let dialog = null;
let openedAt = 0;

workspace.windowActivated.connect(w => {
    if (dialog && w !== dialog && Date.now() - openedAt < GRACE) {
        workspace.activeWindow = dialog;
    }
});

workspace.windowAdded.connect(w => {
    if (w.caption !== TITLE || String(w.resourceClass).indexOf("plasmashell") === -1) {
        return;
    }
    const cursor = workspace.cursorPos;
    const area = workspace.clientArea(KWin.PlacementArea, workspace.screenAt(cursor), workspace.currentDesktop);
    const width = w.frameGeometry.width;
    const height = Math.min(w.frameGeometry.height, area.height);
    w.frameGeometry = {
        x: Math.max(area.x, Math.min(cursor.x - INSET, area.x + area.width - width)),
        y: Math.max(area.y, Math.min(cursor.y - INSET, area.y + area.height - height)),
        width: width,
        height: height
    };
    w.skipTaskbar = true;
    w.skipSwitcher = true;
    w.skipPager = true;
    w.keepAbove = true;
    dialog = w;
    openedAt = Date.now();
    w.closed.connect(() => {
        if (dialog === w) {
            dialog = null;
        }
    });
    workspace.activeWindow = w;
});

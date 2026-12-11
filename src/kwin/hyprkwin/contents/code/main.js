// HyprKWin: tiling estilo Hyprland para KWin (Plasma 6)

const CFG = {
    gapsIn: 6,
    gapsOut: 6,
    // true: una ventana sola ocupa todo sin gaps (smart_gaps de Hyprland); false: conserva gapsOut
    smartGaps: false,
    // máximo de ventanas tileadas por escritorio/monitor; las demás quedan flotando
    maxTiled: 16,
    // tamaño (fracción del área) de una ventana al pasar a flotante; se centra
    floatSize: 0.8,
    // true: oculta la barra de título y los bordes de las ventanas tileadas (más limpio, pero sin
    // bordes no se puede redimensionar desde ellos; usa Meta+clic derecho); false: conserva
    // decoración y se redimensiona arrastrando los bordes
    hideTitlebar: false,
    // clases (resourceClass) que nunca se tilean
    ignore: ["plasmashell", "org.kde.plasmashell", "krunner", "org.kde.krunner", "org.kde.polkit-kde-authentication-agent-1",
             "kruler", "spectacle", "xwaylandvideobridge"],
    // en toda app solo la primera ventana de cada proceso entra al mosaico; las demás
    // (diálogos como «Obtener novedades…») quedan normales. Excepciones: apps cuyas
    // ventanas legítimas comparten proceso y sí deben tilearse
    multiWindowApps: ["firefox", "chromium", "google-chrome", "brave-browser", "code", "vscodium"],
};

let tiled = [];          // orden de inserción de las ventanas tileadas
let floating = new Set(); // ventanas flotantes manualmente
let enabled = true;
let busy = false;
let hidden = new Set();   // ventanas a las que ocultamos la barra de título
let ratios = new Map();   // grupo -> proporciones de las divisiones (ajustables con el ratón)
let info = new Map();     // ventana -> { frame, rect, meta } del último layout aplicado

function showBars(keep) {
    for (const w of Array.from(hidden)) {
        if (keep && keep.has(w)) continue;
        w.noBorder = false;
        hidden.delete(w);
    }
}

// ventana adicional de un proceso que ya tiene otra ventana tileada (típicamente un diálogo)
function isExtraWindow(w) {
    if (CFG.multiWindowApps.indexOf(String(w.resourceClass).toLowerCase()) !== -1) return false;
    const mine = tiled.indexOf(w);
    return tiled.some((o, i) => i < mine && o !== w && o.pid === w.pid);
}

function eligible(w) {
    if (!w || !w.normalWindow || w.transient || w.dock || w.desktopWindow || w.specialWindow) return false;
    if (w.dialog || w.transientFor) return false;
    if (w.minimized || w.fullScreen || !w.resizeable || !w.moveable) return false;
    if (floating.has(w)) return false;
    if (isExtraWindow(w)) return false;
    if (CFG.ignore.indexOf(String(w.resourceClass).toLowerCase()) !== -1) return false;
    return true;
}

function deskOf(w) {
    return w.desktops.length === 1 ? w.desktops[0] : workspace.currentDesktop;
}

function key(w) {
    return w.output.name + "|" + deskOf(w).id;
}

function groups() {
    const g = new Map();
    for (const w of tiled) {
        if (!eligible(w)) continue;
        const k = key(w);
        if (!g.has(k)) g.set(k, []);
        g.get(k).push(w);
    }
    return g;
}

const MIN_RATIO = 0.1, MAX_RATIO = 0.9, TOL = 2;
const SIDES = ["left", "right", "top", "bottom"];

function newRt() { return { x: 0.5, l: 0.5, r: 0.5 }; }   // x: división vertical | l, r: horizontales izq./der.
function newState() { return { top: newRt(), sec: [newRt(), newRt(), newRt(), newRt()] }; }
function stateFor(k) {
    if (!ratios.has(k)) ratios.set(k, newState());
    return ratios.get(k);
}

// layout base (1..4 ventanas):  1 ventana = todo | 2 = mitades | 3 = 1 grande a la izquierda | 4 = 1 3 / 2 4
// Devuelve { rects, meta }; meta[i][lado] describe la división que toca ese borde (null = borde exterior),
// para saber qué proporción ajustar cuando el usuario arrastra ese borde.
function layout4(area, n, rt) {
    const M = (o) => Object.assign({ left: null, right: null, top: null, bottom: null }, o);
    const full = { x: area.x, y: area.y, width: area.width, height: area.height };
    if (n === 1) return { rects: [full], meta: [M({})] };
    const lw = Math.round(area.width * rt.x), rw = area.width - lw;
    const hL = Math.round(area.height * rt.l), hR = Math.round(area.height * rt.r);
    const vx = { rt: rt, key: "x", origin: area.x, size: area.width };
    const hl = { rt: rt, key: "l", origin: area.y, size: area.height };
    const hr = { rt: rt, key: "r", origin: area.y, size: area.height };
    const L = (y, h) => ({ x: area.x, y: y, width: lw, height: h });
    const R = (y, h) => ({ x: area.x + lw, y: y, width: rw, height: h });
    const top = area.y, H = area.height;
    if (n === 2) return { rects: [L(top, H), R(top, H)], meta: [M({ right: vx }), M({ left: vx })] };
    if (n === 3) return {
        rects: [L(top, H), R(top, hR), R(top + hR, H - hR)],
        meta: [M({ right: vx }), M({ left: vx, bottom: hr }), M({ left: vx, top: hr })]
    };
    return {
        rects: [L(top, hL), L(top + hL, H - hL), R(top, hR), R(top + hR, H - hR)],
        meta: [M({ right: vx, bottom: hl }), M({ right: vx, top: hl }),
               M({ left: vx, bottom: hr }), M({ left: vx, top: hr })]
    };
}

// hasta 4 ventanas usa layout4; con más, el área se parte en 4 secciones (1 3 / 2 4) y cada
// sección se subdivide con layout4. La ventana i va a la sección i % 4, así las 4 primeras no se mueven.
function dwindle(area, n, st) {
    if (n <= 4) return layout4(area, n, st.top);
    const secs = layout4(area, 4, st.top);
    const rects = new Array(n), meta = new Array(n);
    for (let s = 0; s < 4; s++) {
        const idx = [];
        for (let i = s; i < n; i += 4) idx.push(i);
        const sub = layout4(secs.rects[s], idx.length, st.sec[s]);
        idx.forEach((wi, k) => {
            rects[wi] = sub.rects[k];
            const m = sub.meta[k];
            // los bordes que coinciden con el borde de la sección heredan la división de la sección
            for (const side of SIDES) if (m[side] === null) m[side] = secs.meta[s][side];
            meta[wi] = m;
        });
    }
    return { rects: rects, meta: meta };
}

// El usuario redimensiona `w` con el ratón (geometría g): mueve las divisiones que tocan los bordes
// arrastrados, así las ventanas vecinas (izquierda/derecha/arriba/abajo) ceden o ganan el espacio.
function applyResize(w, g) {
    const inf = info.get(w);
    if (!inf) return false;
    const f = inf.frame, r = inf.rect;
    let changed = false;
    const setRatio = (desc, pos) => {
        if (!desc) return;
        desc.rt[desc.key] = Math.min(MAX_RATIO, Math.max(MIN_RATIO, (pos - desc.origin) / desc.size));
        changed = true;
    };
    if (Math.abs(g.width - f.width) > TOL) {      // cambió el ancho (si no, fue un movimiento)
        const dL = g.x - f.x, dR = (g.x + g.width) - (f.x + f.width);
        if (Math.abs(dL) > TOL) setRatio(inf.meta.left, r.x + dL);
        if (Math.abs(dR) > TOL) setRatio(inf.meta.right, r.x + r.width + dR);
    }
    if (Math.abs(g.height - f.height) > TOL) {    // cambió el alto
        const dT = g.y - f.y, dB = (g.y + g.height) - (f.y + f.height);
        if (Math.abs(dT) > TOL) setRatio(inf.meta.top, r.y + dT);
        if (Math.abs(dB) > TOL) setRatio(inf.meta.bottom, r.y + r.height + dB);
    }
    return changed;
}

// skip: ventana que el usuario está redimensionando (no se toca mientras arrastra)
function retile(skip) {
    if (!enabled || busy) return;
    busy = true;
    try {
        const now = new Set();
        for (const [, all] of groups()) {
            const list = all.slice(0, CFG.maxTiled);
            const a = workspace.clientArea(KWin.PlacementArea, list[0]);
            const solo = CFG.smartGaps && list.length === 1;
            const o = solo ? 0 : CFG.gapsOut, i = solo ? 0 : CFG.gapsIn / 2;
            const area = { x: a.x + o - i, y: a.y + o - i,
                           width: a.width - 2 * o + 2 * i, height: a.height - 2 * o + 2 * i };
            const lay = dwindle(area, list.length, stateFor(key(list[0])));
            list.forEach((w, idx) => {
                const r = lay.rects[idx];
                now.add(w);
                if (w === skip) return;
                // oculta la barra de título (solo si la ventana tiene decoración del servidor)
                if (CFG.hideTitlebar && !w.noBorder) { w.noBorder = true; hidden.add(w); }
                const frame = { x: r.x + i, y: r.y + i, width: r.width - 2 * i, height: r.height - 2 * i };
                // Sin cambios no se reasigna: cada asignación fuerza a la ventana a reconfigurarse
                const cur = w.frameGeometry;
                if (cur.x !== frame.x || cur.y !== frame.y || cur.width !== frame.width || cur.height !== frame.height) {
                    w.frameGeometry = frame;
                }
                info.set(w, { frame: frame, rect: r, meta: lay.meta[idx] });
            });
        }
        // las que ya no están tileadas (flotantes, minimizadas, etc.) recuperan la barra
        // y olvidan su hueco anterior (si no, moverlas alteraría las proporciones del mosaico)
        for (const w of Array.from(info.keys())) if (!now.has(w)) info.delete(w);
        showBars(now);
    } finally {
        busy = false;
    }
}

function track(w) {
    if (!w.normalWindow || w.specialWindow || CFG.ignore.indexOf(String(w.resourceClass).toLowerCase()) !== -1 || tiled.indexOf(w) !== -1) return;
    tiled.push(w);
    const re = () => retile();
    w.minimizedChanged.connect(re);
    w.fullScreenChanged.connect(re);
    w.desktopsChanged.connect(re);
    w.outputChanged.connect(re);
    // al redimensionar con el ratón, las vecinas se ajustan en vivo
    w.interactiveMoveResizeStepped.connect(g => {
        if (!enabled || !w.resize || !eligible(w) || !info.has(w)) return;
        if (applyResize(w, g)) retile(w);
    });
    // al soltar: guarda el tamaño final; si fue un movimiento, vuelve a su hueco
    w.interactiveMoveResizeFinished.connect(() => {
        // una ventana flotante (o no tileada) no debe afectar al mosaico
        if (!enabled || !eligible(w) || !info.has(w)) return;
        applyResize(w, w.frameGeometry);
        retile();
    });
}

function untrack(w) {
    tiled = tiled.filter(x => x !== w);
    floating.delete(w);
    hidden.delete(w);
    info.delete(w);
    retile();
}

// ---- navegación ----
function center(w) {
    const g = w.frameGeometry;
    return { x: g.x + g.width / 2, y: g.y + g.height / 2 };
}

function neighbor(dir) {
    const cur = workspace.activeWindow;
    if (!cur || !eligible(cur)) return null;
    const c = center(cur);
    let best = null, bestScore = Infinity;
    for (const w of groups().get(key(cur)) || []) {
        if (w === cur) continue;
        const p = center(w);
        const dx = p.x - c.x, dy = p.y - c.y;
        const along = dir === "left" ? -dx : dir === "right" ? dx : dir === "up" ? -dy : dy;
        if (along <= 0) continue;
        const across = (dir === "left" || dir === "right") ? Math.abs(dy) : Math.abs(dx);
        const score = along + across * 2;
        if (score < bestScore) { bestScore = score; best = w; }
    }
    return best;
}

function focusDir(dir) {
    const n = neighbor(dir);
    if (n) workspace.activeWindow = n;
}

function swapDir(dir) {
    const cur = workspace.activeWindow;
    const n = neighbor(dir);
    if (!cur || !n) return;
    const a = tiled.indexOf(cur), b = tiled.indexOf(n);
    tiled[a] = n;
    tiled[b] = cur;
    retile();
}

function toggleFloat() {
    const w = workspace.activeWindow;
    if (!w || !w.normalWindow) return;
    if (floating.has(w)) {
        floating.delete(w);
        retile();
        return;
    }
    floating.add(w);
    retile();   // reordena el resto y devuelve la barra de título
    // centra la ventana en el área de trabajo con tamaño floatSize del área
    const a = workspace.clientArea(KWin.PlacementArea, w);
    const width = Math.round(a.width * CFG.floatSize);
    const height = Math.round(a.height * CFG.floatSize);
    w.frameGeometry = { x: Math.round(a.x + (a.width - width) / 2),
                        y: Math.round(a.y + (a.height - height) / 2), width: width, height: height };
}

function toggleEnabled() {
    enabled = !enabled;
    if (enabled) retile(); else showBars();
    showOsd(enabled ? "Tiling ON" : "Tiling OFF");
}

const minimizedStack = [];

function minimizeActive() {
    const w = workspace.activeWindow;
    if (!w || !w.normalWindow || !w.minimizable) return;
    minimizedStack.push(w);
    w.minimized = true;   // minimizedChanged dispara retile()
}

function restoreMinimized() {
    while (minimizedStack.length) {
        const w = minimizedStack.pop();
        if (w.minimized) {
            w.minimized = false;
            workspace.activeWindow = w;
            return;
        }
    }
}

function showOsd(text) {
    callDBus("org.kde.plasmashell", "/org/kde/osdService",
             "org.kde.osdService", "showText", "window-duplicate", text);
}

// ---- init ----
workspace.windowList().forEach(track);
workspace.windowAdded.connect(w => { track(w); retile(); });
workspace.windowRemoved.connect(untrack);
workspace.currentDesktopChanged.connect(retile);
workspace.screensChanged.connect(retile);
workspace.virtualScreenGeometryChanged.connect(retile);

for (const [name, k, dir] of [["Left", "Left", "left"], ["Right", "Right", "right"],
                              ["Up", "Up", "up"], ["Down", "Down", "down"]]) {
    registerShortcut("HyprKWin: Focus " + name, "HyprKWin: Focus " + name,
                     "Meta+Ctrl+" + k, () => focusDir(dir));
    registerShortcut("HyprKWin: Swap " + name, "HyprKWin: Swap " + name,
                     "Meta+" + k, () => swapDir(dir));
}
registerShortcut("HyprKWin: Toggle floating", "HyprKWin: Toggle floating", "Meta+Ctrl+V", toggleFloat);
registerShortcut("HyprKWin: Toggle tiling", "HyprKWin: Toggle tiling", "Meta+Shift+T", toggleEnabled);
registerShortcut("HyprKWin: Minimize", "HyprKWin: Minimize", "Meta+Ctrl+M", minimizeActive);
registerShortcut("HyprKWin: Restore minimized", "HyprKWin: Restore minimized", "Meta+Ctrl+Shift+M", restoreMinimized);
registerShortcut("HyprKWin: Retile", "HyprKWin: Retile", "Meta+Ctrl+R", () => { ratios.clear(); retile(); });

retile();

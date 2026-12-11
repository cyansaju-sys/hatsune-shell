"use strict";

// Desliza la ventana entera (fondo, sombra y difuminado incluidos) desde el borde derecho.
// Desde el widget solo se podía mover el contenido, y lo que pinta KWin se quedaba quieto.

const OPEN_MS = 520;
const CLOSE_MS = 300;

// El centro de control es el único popup de Plasma pegado al borde derecho y casi tan alto
// como la pantalla; así no se toca ningún otro
function isSidebar(window) {
    if (!window.appletPopup || !window.screen) {
        return false;
    }
    const area = window.screen.geometry;
    const box = window.frameGeometry;
    return box.height > area.height * 0.7 && box.x + box.width >= area.x + area.width - 24;
}

// Distancia hasta quedar fuera de la pantalla por la derecha
function offset(window) {
    const area = window.screen.geometry;
    return area.x + area.width - window.frameGeometry.x;
}

function slide(window, role, from, to, duration, curve) {
    // force: se adelanta al deslizamiento y al fundido de popups de KWin
    if (!effect.grab(window, role, true)) {
        return null;
    }
    return animate({
        window: window,
        duration: duration,
        curve: curve,
        type: Effect.Translation,
        from: { value1: from, value2: 0 },
        to: { value1: to, value2: 0 },
    });
}

effects.windowAdded.connect(window => {
    if (effects.hasActiveFullScreenEffect || !isSidebar(window)) {
        return;
    }
    window.hatsuneSlideIn = slide(window, Effect.WindowAddedGrabRole, offset(window), 0,
        animationTime(OPEN_MS), QEasingCurve.OutQuint);
});

effects.windowClosed.connect(window => {
    if (effects.hasActiveFullScreenEffect || window.skipsCloseAnimation || !isSidebar(window)) {
        return;
    }
    if (window.hatsuneSlideIn) {
        cancel(window.hatsuneSlideIn);
        delete window.hatsuneSlideIn;
    }
    slide(window, Effect.WindowClosedGrabRole, 0, offset(window),
        animationTime(CLOSE_MS), QEasingCurve.InCubic);
});

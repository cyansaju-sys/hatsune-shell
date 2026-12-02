// Se ejecuta dentro de plasmashell (install.sh --panel).
// En el panel superior: quita los widgets que el centro de control sustituye y añade
// la bandeja del sistema (apps en segundo plano) y el centro de control.
const replaced = ["local.laetum.controlcenter", "KdeControlStation", "org.kde.plasma.clipboard",
                  "org.kde.plasma.notifications", "hatsune.controlcenter"];
const top = panels().filter(p => p.location === "top");

if (top.length === 0) {
    print("No hay ningún panel superior: añade el widget a mano\n");
}

for (const panel of top) {
    const widgets = panel.widgets();
    for (const widget of widgets) {
        if (replaced.includes(widget.type)) {
            widget.remove();
        }
    }

    let tray = panel.widgets().find(w => w.type === "org.kde.plasma.systemtray");
    if (!tray) {
        tray = panel.addWidget("org.kde.plasma.systemtray");
    }

    panel.addWidget("hatsune.controlcenter").globalShortcut = "Meta+V";
    // install.sh usa estos identificadores para configurar la bandeja
    print("TRAY " + panel.id + " " + tray.id + "\n");
}

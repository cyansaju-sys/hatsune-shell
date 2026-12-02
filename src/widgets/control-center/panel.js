// Se ejecuta dentro de plasmashell (install.sh --panel).
// En el panel superior quita los widgets que el centro de control sustituye y lo añade.
// No necesita la bandeja del sistema.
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

    panel.addWidget("hatsune.controlcenter").globalShortcut = "Meta+V";
    print("OK\n");
}

// Se ejecuta dentro de plasmashell (install.sh --panel).
// Añade el buscador (invisible) a un panel y le da Alt+Espacio.
const all = panels();
const target = all.find(p => p.location === "top") || all[0];

if (!target) {
    print("No hay ningún panel: añade el widget a mano\n");
} else {
    for (const panel of all) {
        for (const widget of panel.widgets()) {
            if (widget.type === "hatsune.runner") {
                widget.remove();
            }
        }
    }
    target.addWidget("hatsune.runner").globalShortcut = "Alt+Space";
    print("OK\n");
}

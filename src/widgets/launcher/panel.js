// Se ejecuta dentro de plasmashell (install.sh --panel).
// En el panel superior sustituye el lanzador anterior por el de Hatsune.
const replaced = ["AndromedaLauncher", "org.kde.plasma.kickoff", "org.kde.plasma.kickoffclassic",
                  "org.kde.plasma.kicker", "hatsune.launcher"];
const top = panels().filter(p => p.location === "top");

if (top.length === 0) {
    print("No hay ningún panel superior: añade el widget a mano\n");
}

for (const panel of top) {
    for (const widget of panel.widgets()) {
        if (replaced.includes(widget.type)) {
            widget.remove();
        }
    }
    panel.addWidget("hatsune.launcher");
    print("OK\n");
}

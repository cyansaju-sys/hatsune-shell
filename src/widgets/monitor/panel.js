// Se ejecuta dentro de plasmashell (install.sh --panel).
// En el panel superior pone el monitor donde estaba KVitals; si no estaba, lo añade al final.
const replaced = ["org.kde.plasma.kvitals", "hatsune.monitor"];
const top = panels().filter(p => p.location === "top");

if (top.length === 0) {
    print("No hay ningún panel superior: añade el widget a mano\n");
}

for (const panel of top) {
    const old = panel.widgets().filter(w => replaced.includes(w.type));
    const index = old.length > 0 ? old[0].index : -1;
    for (const widget of old) {
        widget.remove();
    }
    const monitor = panel.addWidget("hatsune.monitor");
    if (index >= 0) {
        monitor.index = index;
    }
    print("OK\n");
}

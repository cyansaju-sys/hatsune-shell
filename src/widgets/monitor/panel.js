// Se ejecuta dentro de plasmashell (install.sh --panel).
// En el panel superior pone el monitor donde estaba KVitals; si no estaba, lo añade al final.
const replaced = ["org.kde.plasma.kvitals", "hatsune.monitor"];
const top = panels().filter(p => p.location === "top");

// Panel Colorizer repinta el texto del widget al abrir su popup y al cerrarlo no sabe devolverlo:
// RAM y GPU se quedaban en blanco. Se le pide que respete los colores del monitor.
function keepColors(panel, monitor) {
    for (const colorizer of panel.widgets("luisbocanegra.panel.colorizer")) {
        colorizer.currentConfigGroup = ["General"];
        const config = JSON.parse(colorizer.readConfig("forceForegroundColor", "") || '{"reloadInterval": 250}');
        config.widgets = (config.widgets || []).filter(w => w.name !== monitor.type);
        config.widgets.push({
            name: monitor.type, id: monitor.id,
            method: { mask: false, multiEffect: false }, reload: false, keepOriginal: true
        });
        colorizer.writeConfig("forceForegroundColor", JSON.stringify(config));
        colorizer.reloadConfig();
    }
}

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
    keepColors(panel, monitor);
    print("OK\n");
}

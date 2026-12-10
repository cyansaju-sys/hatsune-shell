// Se ejecuta dentro de plasmashell (install.sh --panel).
// En cada panel inferior cambia el gestor de tareas por el dock, con las mismas apps fijadas.
const replaced = ["org.kde.plasma.icontasks", "org.kde.plasma.taskmanager"];
let changed = 0;

// Sin el borde de Panel Colorizer y un poco más alto: el tamaño de los iconos sale del alto
function style(panel) {
    panel.height = 46;
    for (const colorizer of panel.widgets("luisbocanegra.panel.colorizer")) {
        colorizer.currentConfigGroup = ["General"];
        const settings = JSON.parse(colorizer.readConfig("globalSettings", "{}"));
        const border = settings.panel?.normal?.border;
        if (border) {
            border.enabled = false;
            colorizer.writeConfig("globalSettings", JSON.stringify(settings));
            colorizer.reloadConfig();
        }
    }
}

for (const panel of panels().filter(p => p.location === "bottom")) {
    const old = panel.widgets().find(w => replaced.includes(w.type));
    if (!old) {
        continue;
    }
    old.currentConfigGroup = ["General"];
    const launchers = String(old.readConfig("launchers", ""));
    const index = old.index;

    const dock = panel.addWidget("hatsune.dock");
    if (launchers !== "") {
        dock.currentConfigGroup = ["General"];
        dock.writeConfig("launchers", launchers.split(","));
        dock.reloadConfig();
    }
    old.remove();
    dock.index = index;
    style(panel);
    changed++;
}

print(changed > 0 ? "OK\n" : "No hay ningún dock que sustituir: añade el widget a mano\n");

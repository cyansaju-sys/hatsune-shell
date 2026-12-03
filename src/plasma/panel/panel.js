// Se ejecuta dentro de plasmashell (install.sh), que antes define `colorizerSettings`.
// Deja el panel superior de cada pantalla que lo tenga (o crea uno) con estos widgets y en este orden.
const layout = [
    "com.github.kenansalar.plasma-gnome-pager",
    "org.kde.plasma.catwalk",
    "hatsune.monitor",
    "org.kde.plasma.colorpicker",
    "org.kde.plasma.panelspacer",
    "hatsune.calendar",
    "org.kde.plasma.panelspacer",
    "hatsune.player",
    "hatsune.controlcenter",
    "luisbocanegra.panel.colorizer",
    "hatsune.launcher",
    "hatsune.runner"
];
const shortcuts = { "hatsune.controlcenter": "Meta+V", "hatsune.runner": "Alt+Space" };

// Ajustes propios de cada widget (grupo General)
const settings = {
    // Reloj en 12 horas con AM/PM
    "hatsune.calendar": { timeFormat: 2, showSeconds: false },
    // Accesos del centro de control
    "hatsune.controlcenter": {
        shortcuts: ["com.valvesoftware.Steam.desktop", "com.discordapp.Discord.desktop",
                    "io.github.tobagin.karere.desktop", "org.prismlauncher.PrismLauncher.desktop",
                    "org.vinegarhq.Sober.desktop", "spotify.desktop", "org.telegram.desktop.desktop",
                    "epic_games_launcher.desktop"]
    }
};

const missing = layout.filter(type => !knownWidgetTypes.includes(type));
if (missing.length > 0) {
    // Sin tocar nada: quitar widgets y no poder reponerlos dejaría el panel a medias
    print("Faltan widgets: " + missing.join(", ") + "\n");
} else {
    let top = panels().filter(p => p.location === "top");
    if (top.length === 0) {
        const panel = new Panel;
        panel.location = "top";
        top = [panel];
    }

    for (const panel of top) {
        panel.height = 38;
        panel.floating = false;
        panel.lengthMode = "fill";
        panel.hiding = "none";
        panel.opacity = "translucent";

        // Los widgets que ya estaban conservan sus ajustes; solo se añaden los que faltan
        const old = panel.widgets();
        const used = [];
        const widgets = layout.map(type => {
            const widget = old.find(w => w.type === type && !used.includes(w.id)) || panel.addWidget(type);
            used.push(widget.id);
            return widget;
        });
        old.filter(w => !used.includes(w.id)).forEach(w => w.remove());
        widgets.forEach((widget, index) => {
            widget.index = index;
            if (shortcuts[widget.type]) {
                widget.globalShortcut = shortcuts[widget.type];
            }
            if (settings[widget.type]) {
                widget.currentConfigGroup = ["General"];
                for (const [key, value] of Object.entries(settings[widget.type])) {
                    widget.writeConfig(key, value);
                }
                widget.reloadConfig();
            }
        });

        // Panel Colorizer: su aspecto, oculto, y sin repintar el monitor (se quedaba en blanco)
        const monitor = widgets[layout.indexOf("hatsune.monitor")];
        const colorizer = widgets[layout.indexOf("luisbocanegra.panel.colorizer")];
        colorizer.currentConfigGroup = ["General"];
        colorizer.writeConfig("globalSettings", JSON.stringify(colorizerSettings));
        colorizer.writeConfig("hideWidget", true);
        colorizer.writeConfig("forceForegroundColor", JSON.stringify({
            reloadInterval: 250,
            widgets: [{
                name: monitor.type, id: monitor.id,
                method: { mask: false, multiEffect: false }, reload: false, keepOriginal: true
            }]
        }));
        colorizer.reloadConfig();
    }
    print("OK\n");
}

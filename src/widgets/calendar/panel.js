// Se ejecuta dentro de plasmashell (install.sh --panel).
// En el panel superior sustituye el reloj digital por el calendario, en el mismo sitio.
const replaced = ["org.kde.plasma.digitalclock", "hatsune.calendar"];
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
    const calendar = panel.addWidget("hatsune.calendar");
    if (index >= 0) {
        calendar.index = index;
    }
    print("OK\n");
}

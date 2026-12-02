// Se ejecuta dentro de plasmashell (install.sh --panel).
// Añade el reproductor al panel superior, sin duplicarlo.
const top = panels().filter(p => p.location === "top");

if (top.length === 0) {
    print("No hay ningún panel superior: añade el widget a mano\n");
}

for (const panel of top) {
    if (!panel.widgets().some(w => w.type === "hatsune.player")) {
        panel.addWidget("hatsune.player");
    }
    print("OK\n");
}

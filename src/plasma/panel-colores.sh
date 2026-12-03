#!/usr/bin/env bash
# Hace que el fondo de los paneles con Panel Colorizer siga el color de ventana
# del esquema activo, en lugar de un color fijo.
# Uso: ./src/plasma/panel-colores.sh
set -euo pipefail

conf="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
backup="$conf.bak.$(date +%Y%m%d%H%M%S)"
cp "$conf" "$backup"
echo "Copia del panel anterior: $backup"

script='
var total = 0;
panels().forEach(function (panel) {
    panel.widgets("luisbocanegra.panel.colorizer").forEach(function (widget) {
        widget.currentConfigGroup = ["General"];
        var ajustes = JSON.parse(widget.readConfig("globalSettings", "{}"));
        var fondo = ajustes.panel && ajustes.panel.normal && ajustes.panel.normal.backgroundColor;
        if (!fondo) return;
        fondo.sourceType = 1; // 0 = color propio, 1 = color del sistema
        fondo.systemColor = "backgroundColor";
        fondo.systemColorSet = "Window";
        widget.writeConfig("globalSettings", JSON.stringify(ajustes));
        widget.reloadConfig();
        total++;
    });
});
print("OK " + total);
'

result="$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$script")"
if ! grep -q '^OK' <<<"$result"; then
  echo "$result" >&2
  exit 1
fi
echo "Paneles actualizados: ${result#OK }"

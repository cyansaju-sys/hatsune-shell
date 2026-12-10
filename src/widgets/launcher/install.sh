#!/usr/bin/env bash
# Instala el lanzador de aplicaciones Hatsune (plasmoid de KDE Plasma 6).
# Uso: ./src/widgets/launcher/install.sh [--panel]
#   --panel  además lo coloca en el panel superior en lugar del lanzador anterior
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

case "${1:-}" in
  ""|--panel) ;;
  *) echo "Uso: $0 [--panel]" >&2; exit 1 ;;
esac

command -v kpackagetool6 &>/dev/null || { echo "Se necesita KDE Plasma 6" >&2; exit 1; }

kpackagetool6 --type Plasma/Applet -i "$DIR" 2>/dev/null \
  || kpackagetool6 --type Plasma/Applet -u "$DIR"

if [[ ${1:-} == --panel ]]; then
  conf="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
  backup="$conf.bak.$(date +%Y%m%d%H%M%S)"
  cp "$conf" "$backup"
  echo "Copia del panel anterior: $backup"

  result="$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$DIR/panel.js")")"
  if ! grep -q '^OK' <<<"$result"; then
    echo "$result"
    exit 1
  fi
  echo "Lanzador colocado en el panel superior"
else
  echo "Instalado. Añádelo con «Añadir widgets» o ejecuta: $0 --panel"
fi

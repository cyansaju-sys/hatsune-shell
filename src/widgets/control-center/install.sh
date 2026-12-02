#!/usr/bin/env bash
# Instala el centro de control Hatsune (plasmoid de KDE Plasma 6).
# Uso: ./src/widgets/control-center/install.sh [--panel]
#   --panel  además lo coloca en el panel superior junto con la bandeja del sistema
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
  # Que el historial del portapapeles guarde también imágenes
  kwriteconfig6 --file klipperrc --group General --key IgnoreImages false

  # Meta+V pasa del popup de Klipper al centro de control
  busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel \
    setForeignShortcutKeys 'asa(ai)' 4 plasmashell show-on-mouse-pos plasmashell show-on-mouse-pos 0

  result="$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$DIR/panel.js")")"
  if ! grep -q '^TRAY ' <<<"$result"; then
    echo "$result"
    exit 1
  fi

  # La bandeja crea sus applets al arrancar; después se ocultan los del sistema tras la flecha,
  # para que a la vista queden solo las apps en segundo plano. Siguen cargados (teclas de
  # volumen y brillo, avisos y portapapeles). Se escribe con plasmashell parado.
  sleep 3
  systemctl --user stop plasma-plasmashell.service
  while read -r _ panel tray; do
    group=(--file "$conf" --group Containments --group "$panel" --group Applets --group "$tray" --group General)
    items="$(kreadconfig6 "${group[@]}" --key extraItems)"
    [[ -n $items ]] && kwriteconfig6 "${group[@]}" --key hiddenItems "$items"
  done < <(grep '^TRAY ' <<<"$result")
  systemctl --user start plasma-plasmashell.service
  echo "Centro de control y bandeja del sistema colocados en el panel superior"
else
  echo "Instalado. Añádelo con «Añadir widgets» o ejecuta: $0 --panel"
fi

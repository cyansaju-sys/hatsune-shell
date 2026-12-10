#!/usr/bin/env bash
# Instala el centro de control Hatsune (plasmoid de KDE Plasma 6).
# Uso: ./src/widgets/control-center/install.sh [--panel]
#   --panel  además lo coloca en el panel superior
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

case "${1:-}" in
  ""|--panel) ;;
  *) echo "Uso: $0 [--panel]" >&2; exit 1 ;;
esac

command -v kpackagetool6 &>/dev/null || { echo "Se necesita KDE Plasma 6" >&2; exit 1; }

kpackagetool6 --type Plasma/Applet -i "$DIR" 2>/dev/null \
  || kpackagetool6 --type Plasma/Applet -u "$DIR"

# Script de KWin que coloca el diálogo del portapapeles junto al cursor
KWIN="$DIR/../../kwin/hatsune-clipboard"
kpackagetool6 --type KWin/Script -i "$KWIN" 2>/dev/null \
  || kpackagetool6 --type KWin/Script -u "$KWIN"
kwriteconfig6 --file kwinrc --group Plugins --key hatsune-clipboardEnabled true
# si ya estaba cargado, se descarga para que KWin lea la versión nueva
qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript hatsune-clipboard >/dev/null
qdbus6 org.kde.KWin /KWin reconfigure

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
  echo "$result"
  grep -q '^OK' <<<"$result" || exit 1
  # reinicia para cargar la versión instalada y registrar Meta+V
  systemctl --user restart plasma-plasmashell.service
  echo "Centro de control colocado en el panel superior"
else
  echo "Instalado. Añádelo con «Añadir widgets» o ejecuta: $0 --panel"
fi

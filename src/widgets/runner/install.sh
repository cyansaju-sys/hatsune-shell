#!/usr/bin/env bash
# Instala el buscador Hatsune (plasmoid de KDE Plasma 6), al estilo de los de Hyprland.
# Uso: ./src/widgets/runner/install.sh [--panel|--restore]
#   --panel    además desactiva KRunner y lo activa con sus atajos (Alt+Espacio, Alt+F2, Buscar)
#              y al escribir en el escritorio
#   --restore  reactiva KRunner con sus atajos y quita el widget del panel
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

case "${1:-}" in
  ""|--panel|--restore) ;;
  *) echo "Uso: $0 [--panel|--restore]" >&2; exit 1 ;;
esac

command -v kpackagetool6 &>/dev/null || { echo "Se necesita KDE Plasma 6" >&2; exit 1; }

KEYS=hatsune-runner-keys.service
UNITS="$HOME/.config/systemd/user"

# Atajos de KRunner: acción, y después la cantidad y las secuencias de teclas
krunner_keys() {
  local action="$1"
  shift
  busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel \
    setForeignShortcutKeys 'asa(ai)' 4 org.kde.krunner.desktop "$action" KRunner KRunner "$@"
}

evaluate() {
  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"
}

if [[ ${1:-} == --restore ]]; then
  evaluate 'panels().forEach(p => p.widgets().filter(w => w.type === "hatsune.runner").forEach(w => w.remove()))'
  systemctl --user disable --now "$KEYS" 2>/dev/null || true
  rm -f "$UNITS/$KEYS"
  systemctl --user daemon-reload
  systemctl --user unmask plasma-krunner.service
  # Los de fábrica: Alt+Espacio, Alt+F2 y Buscar; Alt+Mayús+F2 para el portapapeles
  krunner_keys _launch 3 4 134217760 0 0 0 4 150994993 0 0 0 4 16777362 0 0 0
  krunner_keys RunClipboard 1 4 184549425 0 0 0
  echo "KRunner reactivado"
  exit 0
fi

kpackagetool6 --type Plasma/Applet -i "$DIR" 2>/dev/null \
  || kpackagetool6 --type Plasma/Applet -u "$DIR"

if [[ ${1:-} == --panel ]]; then
  python3 -c 'import dbus, gi' 2>/dev/null \
    || { echo "Faltan python-dbus y python-gobject" >&2; exit 1; }

  conf="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
  backup="$conf.bak.$(date +%Y%m%d%H%M%S)"
  cp "$conf" "$backup"
  echo "Copia del panel anterior: $backup"

  # Libera los atajos de KRunner y desactiva su servicio
  krunner_keys _launch 0
  krunner_keys RunClipboard 0
  systemctl --user mask --now plasma-krunner.service

  # Ocupa el sitio de KRunner para abrir el buscador al escribir en el escritorio
  install -Dm644 "$DIR/$KEYS" "$UNITS/$KEYS"
  systemctl --user daemon-reload
  systemctl --user enable "$KEYS"
  systemctl --user restart "$KEYS"

  result="$(evaluate "$(cat "$DIR/panel.js")")"
  echo "$result"
  grep -q '^OK' <<<"$result" || exit 1
  # reinicia para cargar la versión instalada y registrar el atajo
  systemctl --user restart plasma-plasmashell.service
  echo "KRunner desactivado; el buscador usa Alt+Espacio, Alt+F2, Buscar o escribir en el escritorio. Para volver: $0 --restore"
else
  echo "Instalado. Para usarlo en lugar de KRunner ejecuta: $0 --panel"
fi

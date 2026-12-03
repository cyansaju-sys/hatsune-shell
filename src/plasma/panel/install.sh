#!/usr/bin/env bash
# Reproduce el panel superior: widgets de Hatsune, widgets de terceros y Panel Colorizer.
# Uso: ./src/plasma/panel/install.sh
# Quita del panel superior los widgets que no estén en panel.js (antes guarda una copia).
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
SRC="$DIR/../.."
PAGER_ID=com.github.kenansalar.plasma-gnome-pager
PAGER_VERSION=1.8.3

command -v kpackagetool6 &>/dev/null || { echo "Se necesita KDE Plasma 6" >&2; exit 1; }

installed() {
  [[ -d "$HOME/.local/share/plasma/plasmoids/$1" || -d "/usr/share/plasma/plasmoids/$1" ]]
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# --- selector de color (repositorios oficiales) ---
pacman -Q kdeplasma-addons &>/dev/null || sudo pacman -S --needed kdeplasma-addons

# --- widgets de terceros ---
# Con yay o paru si los hay; si no, se compila el paquete de AUR con makepkg
aur() {
  installed "$1" && return
  local helper
  if helper=$(command -v yay || command -v paru); then
    "$helper" -S --needed "$2"
  else
    sudo pacman -S --needed git base-devel
    git clone --depth 1 "https://aur.archlinux.org/$2.git" "$tmp/$2"
    (cd "$tmp/$2" && makepkg -si --needed)
  fi
}
aur luisbocanegra.panel.colorizer plasma6-applets-panel-colorizer
aur org.kde.plasma.catwalk plasma6-applets-catwalk

# El paginador no está en AUR: se baja de sus releases
if ! installed "$PAGER_ID"; then
  curl -fL -o "$tmp/pager.plasmoid" \
    "https://github.com/KenanSalar/plasma-gnome-pager/releases/download/v$PAGER_VERSION/$PAGER_ID-$PAGER_VERSION.plasmoid"
  kpackagetool6 --type Plasma/Applet -i "$tmp/pager.plasmoid"
fi

# --- widgets de Hatsune ---
for widget in monitor calendar player control-center launcher runner; do
  "$SRC/widgets/$widget/install.sh"
done

# --- panel ---
conf="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
backup="$conf.bak.$(date +%Y%m%d%H%M%S)"
cp "$conf" "$backup"
echo "Copia del panel anterior: $backup"

# Meta+V y la búsqueda pasan de Klipper y KRunner a los widgets de Hatsune
kwriteconfig6 --file klipperrc --group General --key IgnoreImages false
shortcut() {
  busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel \
    setForeignShortcutKeys 'asa(ai)' 4 "$@"
}
shortcut plasmashell show-on-mouse-pos plasmashell show-on-mouse-pos 0
shortcut org.kde.krunner.desktop _launch KRunner KRunner 0
shortcut org.kde.krunner.desktop RunClipboard KRunner KRunner 0
systemctl --user mask --now plasma-krunner.service

script="const colorizerSettings = $(cat "$DIR/colorizer.json");
$(cat "$DIR/panel.js")"
result="$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$script")"
if ! grep -q '^OK' <<<"$result"; then
  echo "$result" >&2
  exit 1
fi
# reinicia para cargar las versiones instaladas y registrar los atajos
systemctl --user restart plasma-plasmashell.service
echo "Panel superior configurado"
echo "KRunner queda desactivado; para recuperarlo: $SRC/widgets/runner/install.sh --restore"

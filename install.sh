#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
CONFIG_DIR="$HOME/.config"

# Uso: ./install.sh [--hyprkwin]   (sin argumentos instala todo; --hyprkwin solo HyprKWin)
ONLY=""
case "${1:-}" in
  "") ;;
  --hyprkwin) ONLY=hyprkwin ;;
  *) echo "Uso: $0 [--hyprkwin]" >&2; exit 1 ;;
esac

mkdir -p "$CONFIG_DIR"

# --- fastfetch y kitty ---
if [[ $ONLY != hyprkwin ]]; then
  for app in fastfetch kitty; do
    target="$CONFIG_DIR/$app"
    if [[ -e "$target" ]]; then
      backup="${target}.bak.$(date +%Y%m%d%H%M%S)"
      echo "Backing up existing $target -> $backup"
      mv "$target" "$backup"
    fi
    cp -r "$SCRIPT_DIR/src/terminal/$app" "$target"
    echo "Instalado $app en $target"
  done

  # --- iconos Fluent (los usa el tema Hatsune); se instalan desde AUR, no se guardan en el repo ---
  if [[ -d "$HOME/.local/share/icons/Fluent" || -d /usr/share/icons/Fluent ]]; then
    echo "Iconos Fluent ya instalados"
  elif helper=$(command -v yay || command -v paru); then
    "$helper" -S --needed fluent-icon-theme-git \
      || echo "No se pudieron instalar los iconos Fluent; se continúa sin ellos" >&2
  else
    echo "Sin yay ni paru: instala los iconos desde https://github.com/vinceliuice/Fluent-icon-theme" >&2
  fi
fi

# --- HyprKWin (tiling para KWin); solo si hay KDE Plasma 6 ---
if command -v kpackagetool6 &>/dev/null; then
  kpackagetool6 --type KWin/Script -i "$SCRIPT_DIR/src/kwin/hyprkwin" 2>/dev/null \
    || kpackagetool6 --type KWin/Script -u "$SCRIPT_DIR/src/kwin/hyprkwin"
  kwriteconfig6 --file kwinrc --group Plugins --key hyprkwinEnabled true
  # foco que sigue al ratón (follow_mouse de Hyprland); 0 = clic para enfocar
  kwriteconfig6 --file kwinrc --group Windows --key FocusPolicy 1
  # sin barra ni bordes no hay dónde agarrar la ventana: Meta+clic izq. mueve, Meta+clic der. redimensiona (como Hyprland)
  kwriteconfig6 --file kwinrc --group MouseBindings --key CommandAllKey Meta
  kwriteconfig6 --file kwinrc --group MouseBindings --key CommandAll1 Move
  kwriteconfig6 --file kwinrc --group MouseBindings --key CommandAll3 Resize
  qdbus6 org.kde.KWin /KWin reconfigure
  echo "Para ocultar la barra conservando los bordes redimensionables: instala klassy-bin (AUR), actívalo en Decoración de ventanas y oculta la barra de título en su configuración."
  echo "Instalado HyprKWin. Si no ves cambios: cierra sesión o recarga con 'qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.start'"
else
  echo "kpackagetool6 no encontrado: se omite HyprKWin"
fi

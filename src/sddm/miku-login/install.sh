#!/usr/bin/env bash
# Instala el tema miku-login en SDDM SIN activarlo (no cambia tu login actual).
#   ./install.sh           -> solo copia el tema
#   ./install.sh --test    -> lo previsualiza en una ventana
#   ./install.sh --enable  -> además lo activa (backup del conf previo)
#   ./install.sh --disable -> vuelve al tema breeze
set -euo pipefail
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
DEST=/usr/share/sddm/themes/miku-login
CONF=/etc/sddm.conf.d/10-miku-login.conf

case "${1:-}" in
  --test)
    exec sddm-greeter-qt6 --test-mode --theme "$DIR" ;;
  --disable)
    sudo rm -f "$CONF"; echo "Tema desactivado (se usa el de /etc/sddm.conf)"; exit 0 ;;
esac

sudo mkdir -p "$DEST"
sudo cp -r "$DIR"/{Main.qml,metadata.desktop,theme.conf,background,assets} "$DEST"/
echo "Tema copiado a $DEST (aún sin activar)"

if [[ "${1:-}" == "--enable" ]]; then
  sudo mkdir -p /etc/sddm.conf.d
  [[ -e $CONF ]] && sudo cp "$CONF" "$CONF.bak.$(date +%s)"
  printf '[Theme]\nCurrent=miku-login\n' | sudo tee "$CONF" >/dev/null
  echo "Activado. Para revertir: $0 --disable"
fi

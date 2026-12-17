#!/usr/bin/env bash
# Instala todo Hatsune Shell: terminal, HyprKWin y todos los widgets.
# Uso: ./install-todo.sh [--panel]
#   --panel  además coloca los widgets en el panel (modifica el escritorio en uso)
# Sin argumentos solo instala; el panel y el login (src/sddm/miku-login/install.sh) van aparte.
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

OPCION=""
case "${1:-}" in
  "") ;;
  --panel) OPCION="--panel" ;;
  *) echo "Uso: $0 [--panel]" >&2; exit 1 ;;
esac

"$DIR/install.sh"

fallos=()
for widget in "$DIR"/src/widgets/*/; do
  nombre="$(basename "$widget")"
  echo "== Widget $nombre"
  # un widget que falle no debe impedir instalar el resto
  "$widget/install.sh" $OPCION || fallos+=("$nombre")
done

if (( ${#fallos[@]} )); then
  echo "Fallaron: ${fallos[*]}" >&2
  exit 1
fi
echo "Todo instalado."

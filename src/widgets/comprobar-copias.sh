#!/usr/bin/env bash
# Comprueba que los componentes QML comunes copiados en cada widget no se hayan desviado.
# Uso: ./src/widgets/comprobar-copias.sh
# Sale con error si algún componente tiene copias distintas (corrige una y revisa las demás).
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
desviados=0

# Solo se comparan los nombres que aparecen en más de un widget
while read -r nombre; do
  mapfile -t copias < <(find "$DIR" -path '*/components/*' -name "$nombre" | sort)
  (( ${#copias[@]} > 1 )) || continue
  mapfile -t sumas < <(md5sum "${copias[@]}" | cut -d' ' -f1 | sort -u)
  if (( ${#sumas[@]} > 1 )); then
    desviados=1
    echo "✗ $nombre: ${#sumas[@]} versiones distintas"
    md5sum "${copias[@]}" | sed "s|$DIR/||;s|^|    |"
  else
    echo "✓ $nombre (${#copias[@]} copias iguales)"
  fi
done < <(find "$DIR" -path '*/components/*' -name '*.qml' -printf '%f\n' | sort -u)

exit "$desviados"

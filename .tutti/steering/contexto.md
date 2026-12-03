---
inclusion: always
---

# Hatsune Shell

Entorno Linux personal con tema Hatsune Miku: terminal, tiling, widgets de Plasma y login. El objetivo es Arch Linux con KDE Plasma 6 (Qt 6). Es un proyecto en desarrollo.

## Estructura

`src/` se agrupa por tipo:

| Ruta | Contenido |
|---|---|
| `src/terminal/` | `fastfetch/`, `kitty/`, `zsh/` |
| `src/kwin/hyprkwin/` | Script de KWin (JS): tiling al estilo de Hyprland |
| `src/kwin/hatsune-decoration/` | Decoración de ventanas (C++/CMake), derivada de Breeze |
| `src/plasma/` | `panel/`, `color-schemes/`, `desktoptheme/`, `look-and-feel/` y scripts auxiliares |
| `src/sddm/miku-login/` | Tema de login (QML) |
| `src/widgets/<nombre>/` | Un plasmoid por carpeta |

- Un widget nuevo va en su propia carpeta dentro de `src/widgets/`.
- `./install.sh` (raíz) solo instala fastfetch, kitty, los iconos Fluent y HyprKWin. Los widgets, el panel y el login tienen su propio `install.sh`.
- `src/plasma/desktoptheme/` tiene fondos generados por `src/plasma/generar-fondos.py`: cambia los valores del script y vuelve a ejecutarlo, no edites esos `.svgz` a mano.
- La decoración conserva los nombres `breeze*` y las licencias del original (`AUTHORS`, `LICENSES/`): no los quites. El resto del repo es MIT.

## Widgets

Estructura: `metadata.json` (Id `hatsune.<nombre>`), `contents/ui/main.qml`, `install.sh` y `panel.js`. Según el widget: `Compact.qml`, `Panel.qml`, `components/`, `contents/config/`, `contents/code/`.

- Cada widget es un paquete autónomo: los componentes comunes (`Appear`, `Label`, `Tile`…) están copiados en cada uno. Si corriges uno, revisa sus copias en los demás.
- Colores: salen del esquema activo (`Kirigami.Theme`, `colorSet: View`) y se definen como propiedades en `main.qml` (`bg`, `fg`, `accent`, `raised`, `dim`, con `mix()` para los tonos). No escribas colores fijos nuevos.
- Estilo: fondo opaco como el panel, acento del esquema y formas redondeadas.
- Reutiliza el patrón de un widget existente antes de inventar otro.

## Scripts de instalación

- Bash con `set -euo pipefail` y rutas relativas a la carpeta del propio script.
- Cabecera comentada con el uso; un argumento desconocido muestra el uso y sale con error.
- Instalar y actualizar: `kpackagetool6 ... -i || kpackagetool6 ... -u`.
- Sin argumentos solo se instala. Lo que modifica el escritorio va detrás de una opción (`--panel`, `--enable`).
- Antes de sobrescribir configuración del usuario se hace una copia `.bak.<fecha>`.
- `panel.js` se ejecuta dentro de `plasmashell` (`evaluateScript`) e imprime `OK` si fue bien.

## Idioma y documentación

- Comentarios, textos de la interfaz, mensajes de los scripts y documentación en español. Los comentarios explican el porqué, en pocas líneas.
- Un cambio visible para el usuario (función, atajo, opción o dependencia) se refleja en `README.md`; los atajos de HyprKWin, también en `docs/comandos.md`.

## Git

- Commits convencionales en español: `feat(panel): ...`, `refactor: ...`.
- Se trabaja en `cris_changes`; la rama principal es `main`.

## Comprobaciones

No hay tests ni CI.

- Scripts de Bash: `bash -n <script>`.
- Login: `./src/sddm/miku-login/install.sh --test` lo previsualiza sin activarlo.
- Widgets: instalar con su `install.sh` y probar en Plasma.
- Pide permiso antes de ejecutar algo que cambie el escritorio en uso o use `sudo`: `--panel`, `--restore`, `--enable`, `--disable`, `src/plasma/panel/install.sh`, `src/plasma/panel-colores.sh` o reiniciar `plasmashell`.

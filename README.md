<div align="center">

# Hatsune Shell

**Mi entorno Linux personal: terminal, tiling y login, todo con tema Miku** 💙

> 🚧 **Proyecto en proceso.** Aún está en desarrollo: puede cambiar, y algunas partes están incompletas.

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)
![KDE Plasma](https://img.shields.io/badge/KDE_Plasma_6-1D99F3?style=for-the-badge&logo=kde&logoColor=white)
![Kitty](https://img.shields.io/badge/Kitty-6C5CE7?style=for-the-badge&logo=gnometerminal&logoColor=white)
![Zsh](https://img.shields.io/badge/Zsh-F15A24?style=for-the-badge&logo=zsh&logoColor=white)
[![MIT](https://img.shields.io/badge/Licencia-MIT-green?style=for-the-badge)](./LICENSE)

[Instalación](#-instalación) ·
[fastfetch](#-fastfetch) ·
[kitty](#-kitty) ·
[zsh](#-zsh) ·
[miku-login](#-miku-login-tema-sddm) ·
[HyprKWin](#-hyprkwin-tiling-para-kwin) ·
[Centro de control](#%EF%B8%8F-centro-de-control) ·
[Lanzador](#-lanzador-de-aplicaciones) ·
[Buscador](#-buscador) ·
[Reproductor](#-reproductor) ·
[Calendario](#-calendario) ·
[Monitor](#-monitor-del-sistema) ·
[Dock](#-dock)

</div>

---

## 📦 Instalación

Clona el repositorio y ejecuta `install.sh`.

```bash
git clone https://github.com/cyansaju-sys/hatsune-shell.git && cd hatsune-shell && ./install.sh
```

| Comando | Qué hace |
|---|---|
| `./install.sh` | Copia `fastfetch` y `kitty` a `~/.config/` (con backup de lo existente), instala los iconos Fluent (AUR) si faltan e instala `hyprkwin` si hay KDE Plasma 6 |
| `./install.sh --hyprkwin` | Instala **solo** HyprKWin; no toca `fastfetch`, `kitty` ni los iconos |
| `./install-todo.sh` | Ejecuta `install.sh` e instala todos los widgets de `src/widgets/` (un fallo no detiene al resto) |
| `./install-todo.sh --panel` | Lo mismo, y además coloca cada widget en el panel (modifica el escritorio en uso) |
| `./src/widgets/comprobar-copias.sh` | Avisa si los componentes QML comunes (`Tile`, `Label`…) copiados en cada widget se han desviado |

> El panel y el login tienen su propio instalador: `src/plasma/panel/install.sh` y `src/sddm/miku-login/install.sh`.

> 🛡️ Antes de sobrescribir, el script guarda tu configuración actual como `<carpeta>.bak.<fecha>`.

---

## ✨ fastfetch

![fastfetch](./docs/capturas/fastfetch.png)

Muestra información del sistema al abrir la terminal, con una imagen personalizada (Miku) renderizada con el protocolo gráfico de Kitty.

<details>
<summary><b>📥 Dependencias e instalación manual</b></summary>

<br>

**Arch Linux y derivadas**
```bash
pacman -S fastfetch
```

**Debian y derivadas**
```bash
apt install fastfetch
```

**Instalación manual** (incluida en `./install.sh`)
```bash
mkdir -p ~/.config/fastfetch
cp -r src/terminal/fastfetch ~/.config/fastfetch
```

</details>

### 📊 Módulos que muestra

| Módulo | Descripción | Módulo | Descripción |
|---|---|---|---|
| 🐧 Kernel | Versión del kernel | 🧠 CPU | Procesador |
| 📦 Packages | Paquetes instalados | 🎮 GPU | Tarjeta gráfica |
| 🪟 WM | Gestor de ventanas | 💾 Memory | RAM usada / total |
| 🎨 Icons | Tema de iconos | 🔄 Swap | Swap usada / total |
| 🔤 Font | Fuente del sistema | 🌐 Network | IP local |
| ⏱️ Uptime | Tiempo encendido | | |

### 📝 Notas

- El logo requiere **Kitty** (usa `type: "kitty"` para el protocolo gráfico).
- Para cambiar la imagen, reemplaza `~/.config/fastfetch/images/miku.png` y ajusta `width`/`height` en `config.jsonc` si hace falta.
- Para ejecutarlo al abrir la terminal, mira la sección [zsh](#-zsh).

---

## 🐱 kitty

![kitty](./docs/capturas/kitty.png)

Emulador de terminal con soporte de GPU, protocolo gráfico, pestañas y mucha personalización.

<details>
<summary><b>📥 Dependencias e instalación manual</b></summary>

<br>

**Arch Linux y derivadas**
```bash
pacman -S kitty
```

**Debian y derivadas**
```bash
apt install kitty
```

> 💡 **Opcional:** instala una Nerd Font para ver bien los iconos (ej. JetBrains Mono Nerd Font).
> ```bash
> pacman -S ttf-jetbrains-mono-nerd
> ```

**Instalación manual** (incluida en `./install.sh`)
```bash
mkdir -p ~/.config/kitty
cp -r src/terminal/kitty ~/.config/kitty
```

</details>

### ⚙️ Configuración principal (`kitty.conf`)

| Sección | Opciones destacadas |
|---|---|
| 🔤 Fuente | Tamaño 10pt. Descomenta `font_family` para usar Nerd Font |
| 🪟 Ventana | Padding de 4px, opacidad 85%, recuerda el tamaño al reabrir |
| 🗂️ Tab bar | Estilo powerline slanted en la parte inferior |
| 📜 Scrollback | 10 000 líneas de historial |
| 🔗 URLs | Subrayado curly, se abren con la app por defecto del sistema |
| 📋 Clipboard | Copia automática al seleccionar texto |
| 🐚 Shell | `/usr/bin/zsh` con shell integration activada |
| 🚀 Rendimiento | Repaint delay 8ms, input delay 3ms, sincronizado al monitor |

### ⌨️ Atajos de teclado

| Atajo | Acción |
|---|---|
| `Ctrl+Shift+Enter` | Nueva ventana en el directorio actual |
| `Ctrl+Shift+T` | Nueva pestaña en el directorio actual |
| `Ctrl+=` / `Ctrl+-` / `Ctrl+0` | Aumentar / reducir / restaurar tamaño de fuente |
| `Ctrl+Shift+K` | Limpiar pantalla y scrollback |
| `Ctrl+Shift+U` / `Ctrl+Shift+D` | Scroll una página arriba / abajo |
| `F11` | Pantalla completa |
| `Ctrl+Shift+A M/L` | Subir / bajar opacidad (dynamic opacity) |

---

## 🐚 zsh

Configuración de `~/.zshrc` para ejecutar fastfetch **solo en la primera ventana de Kitty**. Las ventanas siguientes no lo muestran, y si se cierra la que lo ejecutó, la próxima vuelve a mostrarlo.

```bash
cat src/terminal/zsh/zshconf >> ~/.zshrc
```

<details>
<summary><b>📄 Ver el bloque completo</b></summary>

<br>

```zsh
# Run fastfetch only in the first Kitty terminal; resets when that terminal closes
if [[ -n "$KITTY_WINDOW_ID" ]]; then
  _fastfetch_lock="/tmp/.fastfetch_shown_kitty"
  if [[ -f "$_fastfetch_lock" ]]; then
    _fastfetch_pid=$(<"$_fastfetch_lock")
    kill -0 "$_fastfetch_pid" 2>/dev/null || rm -f "$_fastfetch_lock"
    unset _fastfetch_pid
  fi
  if [[ ! -f "$_fastfetch_lock" ]]; then
    echo "$$" > "$_fastfetch_lock"
    fastfetch
    echo
  fi
  unset _fastfetch_lock
fi
```

</details>

### 🔍 Cómo funciona

| Paso | Qué hace |
|---|---|
| `$KITTY_WINDOW_ID` | Solo se activa en Kitty; VSCode, GNOME Terminal, etc. quedan excluidos |
| Lock file | Guarda el PID del shell que corrió fastfetch en `/tmp/.fastfetch_shown_kitty` |
| `kill -0 <pid>` | Comprueba si ese shell sigue vivo sin matarlo |
| PID muerto | Se borra el lock y la próxima terminal corre fastfetch |
| PID vivo | La terminal original sigue abierta; no se repite fastfetch |

---

## 💙 miku-login (tema SDDM)

![miku-login](./docs/capturas/miku-login.png)

Tema de login para SDDM (Qt6) con panel lateral izquierdo (reloj, fecha, selector de usuario, contraseña y sesión) y fondo ilustrado. Vive en `src/sddm/miku-login/`.

El tema **no** se instala con el `./install.sh` principal; tiene su propio script, que por defecto solo copia el tema a `/usr/share/sddm/themes/miku-login` sin activarlo:

```bash
./src/sddm/miku-login/install.sh            # solo copia el tema
./src/sddm/miku-login/install.sh --test     # previsualiza en una ventana
./src/sddm/miku-login/install.sh --enable   # copia y activa (con backup del conf previo)
./src/sddm/miku-login/install.sh --disable  # vuelve al tema anterior
```

---

## 🪟 HyprKWin (tiling para KWin)

![tiling](./docs/capturas/tiling.png)

Script de tiling para **KDE Plasma 6** inspirado en Hyprland (`src/kwin/hyprkwin/`). Las ventanas se acomodan solas en mosaico, con gaps y proporciones que se ajustan arrastrando los bordes.

```bash
./install.sh --hyprkwin
```

### ⌨️ Atajos principales

| Atajo | Acción |
|---|---|
| `Meta+Ctrl+←↑↓→` | Mover el foco |
| `Meta+←↑↓→` | Intercambiar ventana con la vecina |
| `Meta+Ctrl+V` | Alternar ventana flotante |
| `Meta+Shift+T` | Activar/desactivar el tiling |
| `Meta+Ctrl+R` | Reorganizar las ventanas |

📖 Lista completa de atajos, ratón e instalación manual en [docs/comandos.md](./docs/comandos.md).

---

## 🧩 Panel superior

`src/plasma/panel/` guarda el panel superior completo: paginador de escritorios, CatWalk (CPU), monitor, selector de color, reloj centrado, reproductor, centro de control, lanzador, buscador y el aspecto de Panel Colorizer (`colorizer.json`).

```bash
./src/plasma/panel/install.sh
```

Si no hay panel superior, lo crea. Instala lo que falte (el selector de color con `kdeplasma-addons`; Panel Colorizer y CatWalk desde AUR, con `yay`, `paru` o, si no tienes ninguno, `makepkg`; [Plasma Gnome Pager](https://github.com/KenanSalar/plasma-gnome-pager) desde sus releases) y los widgets de Hatsune, quita del panel superior los widgets que no estén en la lista, desactiva KRunner y reinicia `plasmashell`. Antes guarda una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

## 🎛️ Centro de control

Widget para **KDE Plasma 6** (`src/widgets/control-center/`) que ocupa todo el alto libre de la pantalla. Es opaco, con fondo negro como el panel y el acento del esquema de color activo. Usa las mismas formas redondeadas que el lanzador. Al abrirse entra deslizándose desde la derecha, y al cerrarse sale por ese lado. Lo hace el efecto de KWin `hatsune-sidebar`, que instala el mismo `install.sh`.

- **Panel:** las apps en segundo plano (clic para abrir, clic derecho para su menú) y el icono del portapapeles, que abre su historial, y los de notificaciones, Wi-Fi y batería, que abren el centro de control. No necesita la bandeja del sistema: guarda el portapapeles y muestra los avisos por su cuenta.
- **`Meta+V`:** abre junto al cursor el historial del portapapeles, con las mismas tarjetas que las notificaciones y buscador (escribe para filtrar; ↑ ↓ y Enter para copiar, Supr para borrar, Esc para cerrar). Lo coloca el script de KWin `hatsune-clipboard`, que instala el mismo `install.sh`. `--panel` le quita el atajo al popup de Klipper.
- **Inicio:** reproductor (Spotify, navegador…) con carátula y progreso, interruptores, volumen y brillo, accesos a apps (con **+** o clic derecho añades y quitas las que quieras), carpetas y CPU/RAM/disco.
- **Submenús:** Wi-Fi, Bluetooth, sonido y luz nocturna (flecha o clic derecho), además de notificaciones, que se guardan hasta que las borres.

```bash
./src/widgets/control-center/install.sh           # solo instala el widget
./src/widgets/control-center/install.sh --panel   # además lo coloca en el panel superior
```

`--panel` quita los widgets sueltos de portapapeles, notificaciones y otros centros de control. Reinicia `plasmashell` y guarda antes una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

## 🚀 Lanzador de aplicaciones

Widget para **KDE Plasma 6** (`src/widgets/launcher/`) con el mismo fondo negro y acento que el centro de control, una cabecera de Miku, tu foto y un saludo.

- **Búsqueda:** escribe para buscar apps, archivos y más; ↑ ↓ para elegir y Enter para abrir.
- **Favoritos y Todas las apps:** tarjetas o lista (`Tab` cambia de vista, clic derecho añade o quita de favoritos).
- **Sesión:** bloquear, suspender, cerrar sesión, reiniciar y apagar.
- **Clic derecho en el icono:** «Editar aplicaciones…» abre el editor de menús de KDE.

```bash
./src/widgets/launcher/install.sh           # solo instala el widget
./src/widgets/launcher/install.sh --panel   # además sustituye el lanzador del panel superior
```

`--panel` quita Andromeda, Kickoff o Kicker del panel superior y guarda antes una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

## 🔍 Buscador

Widget para **KDE Plasma 6** (`src/widgets/runner/`) que sustituye a KRunner por un buscador al estilo de los de Hyprland (rofi): centrado, opaco y sin oscurecer la pantalla, con borde con el acento y manejado con el teclado. No ocupa sitio en el panel.

- **`Alt+Espacio`, `Alt+F2` o la tecla Buscar** (los atajos de KRunner): abren y cierran. Sin escribir muestra todas las apps; al escribir, apps, archivos, atajos y demás resultados de KRunner, cada uno con su categoría.
- **Escribir en el escritorio:** sin ninguna ventana enfocada, empieza a teclear y el buscador se abre con ese texto. Lo hace un servicio de usuario (`hatsune-runner-keys`, necesita `python-dbus` y `python-gobject`) que ocupa el sitio de KRunner.
- **Teclado:** ↑ ↓ (o `Tab`, `Ctrl+J`/`K`, `Ctrl+N`/`P`) para elegir, Enter para abrir y `Esc` para cerrar. Un clic fuera también cierra.

```bash
./src/widgets/runner/install.sh             # solo instala el widget
./src/widgets/runner/install.sh --panel     # además desactiva KRunner y lo sustituye
./src/widgets/runner/install.sh --restore   # vuelve a KRunner
```

`--panel` desactiva el servicio de KRunner y le quita sus atajos (incluido `Alt+Mayús+F2`, ejecutar el portapapeles, que el buscador no tiene), reinicia `plasmashell` y guarda antes una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

## 🎵 Reproductor

Widget para **KDE Plasma 6** (`src/widgets/player/`) para lo que esté sonando (Spotify, navegador, reproductores…), con el mismo fondo negro y acento que los demás.

- **Panel:** título y anterior, pausa y siguiente, sin fondo. El ancho se ajusta al título hasta un máximo; si no cabe, se desplaza en marquesina. Clic en el título abre el reproductor, clic central pausa y la rueda cambia el volumen de la app. Si no hay ninguna canción cargada, el widget se oculta.
- **Reproductor:** carátula (también difuminada de fondo), progreso con salto y botones de ±10 s, volumen, aleatorio y repetición. Los controles que la app no admita se ven apagados.
- **Letra:** el botón «Letra» la muestra sincronizada (clic en una línea para saltar a ella). Sale de [LRCLIB](https://lrclib.net): solo se consulta con la letra abierta y se le envían el artista y el título.

```bash
./src/widgets/player/install.sh           # solo instala el widget
./src/widgets/player/install.sh --panel   # además lo coloca en el panel superior
```

`--panel` no quita ningún widget y guarda antes una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

## 📅 Calendario

Widget para **KDE Plasma 6** (`src/widgets/calendar/`) con el mismo fondo negro y acento que los demás.

- **Panel:** la hora, sin fondo; clic para abrir el calendario.
- **Formato de hora:** en las preferencias del widget (clic derecho → Configurar): según el sistema, 24 horas o 12 horas con o sin AM/PM, y segundos opcionales.
- **Calendario:** en vertical y por tarjetas, con vistas de días, meses y años (la rueda o las flechas avanzan), botón «Hoy» y pin para dejarlo abierto. Con las flechas del teclado cambias de día.
- **Eventos:** los del día elegido, a partir de los plugins de calendario de Plasma: por ahora los festivos.

```bash
./src/widgets/calendar/install.sh           # solo instala el widget
./src/widgets/calendar/install.sh --panel   # además sustituye el reloj del panel superior
```

`--panel` quita el reloj digital del panel superior, pone este en su sitio y guarda antes una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

## 📊 Monitor del sistema

Widget para **KDE Plasma 6** (`src/widgets/monitor/`) con el mismo fondo negro y acento que los demás.

- **Panel:** memoria usada y uso de la GPU, sin fondo; clic para abrir el monitor.
- **Monitor:** tarjetas plegables de temperatura, ventilador, memoria, procesador, batería, sistema, red, almacenamiento y GPU. Las de lo que el equipo no tenga (ventilador, batería) se ocultan.
- **Accesos:** monitor del sistema, información del equipo y pin para dejarlo abierto.

```bash
./src/widgets/monitor/install.sh           # solo instala el widget
./src/widgets/monitor/install.sh --panel   # además lo coloca en el panel superior
```

`--panel` quita KVitals y pone este en su sitio (si no estaba, lo añade) y guarda antes una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

## 🚢 Dock

Widget para **KDE Plasma 6** (`src/widgets/dock/`) que sustituye al gestor de tareas de solo iconos.

- **Apps:** las fijadas y las abiertas, agrupadas por aplicación, con zoom al pasar el ratón.
- **Ratón:** clic abre, enfoca o minimiza; clic central abre otra ventana; clic derecho abre el menú: controles de música, lista de ventanas, nueva ventana, fijar, minimizar, maximizar, pantalla completa, mantener encima, mover de escritorio y cerrar.

```bash
./src/widgets/dock/install.sh           # solo instala el widget
./src/widgets/dock/install.sh --panel   # además sustituye el dock de los paneles inferiores
```

`--panel` conserva las apps fijadas, quita el borde de Panel Colorizer, ajusta el alto del panel a 46 px y guarda antes una copia como `plasma-org.kde.plasma.desktop-appletsrc.bak.<fecha>`.

---

<div align="center">

Hecho con 💙 por <b>Cristian Yancis</b> · Licencia [MIT](./LICENSE)

</div>

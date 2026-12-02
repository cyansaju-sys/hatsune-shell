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
[HyprKWin](#-hyprkwin-tiling-para-kwin)

</div>

---

## 📦 Instalación

Clona el repositorio y ejecuta `install.sh`.

```bash
git clone https://github.com/cyansaju-sys/hatsune-shell.git && cd hatsune-shell && ./install.sh
```

| Comando | Qué hace |
|---|---|
| `./install.sh` | Copia `fastfetch` y `kitty` a `~/.config/` (con backup de lo existente) e instala `hyprkwin` si hay KDE Plasma 6 |
| `./install.sh --hyprkwin` | Instala **solo** HyprKWin; no toca `fastfetch` ni `kitty` |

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
cp -r src/fastfetch ~/.config/fastfetch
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
cp -r src/kitty ~/.config/kitty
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
cat src/zsh/zshconf >> ~/.zshrc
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

Tema de login para SDDM (Qt6) con panel lateral izquierdo (reloj, fecha, selector de usuario, contraseña y sesión) y fondo ilustrado. Vive en `src/miku-login/`.

El tema **no** se instala con el `./install.sh` principal; tiene su propio script, que por defecto solo copia el tema a `/usr/share/sddm/themes/miku-login` sin activarlo:

```bash
./src/miku-login/install.sh            # solo copia el tema
./src/miku-login/install.sh --test     # previsualiza en una ventana
./src/miku-login/install.sh --enable   # copia y activa (con backup del conf previo)
./src/miku-login/install.sh --disable  # vuelve al tema anterior
```

---

## 🪟 HyprKWin (tiling para KWin)

![tiling](./docs/capturas/tiling.png)

Script de tiling para **KDE Plasma 6** inspirado en Hyprland (`src/hyprkwin/`). Las ventanas se acomodan solas en mosaico, con gaps y proporciones que se ajustan arrastrando los bordes.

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

<div align="center">

Hecho con 💙 por <b>Cristian Yancis</b> · Licencia [MIT](./LICENSE)

</div>

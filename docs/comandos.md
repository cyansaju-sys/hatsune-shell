# HyprKWin – Comandos

## Instalación / actualización

```bash
./install.sh             # instala todo (fastfetch, kitty y HyprKWin)
./install.sh --hyprkwin  # solo HyprKWin; no toca fastfetch ni kitty
```

Hace lo siguiente:

```bash
# Instalar (o actualizar si ya existe) el script de KWin
kpackagetool6 --type KWin/Script -i src/kwin/hyprkwin || kpackagetool6 --type KWin/Script -u src/kwin/hyprkwin

# Activar el script
kwriteconfig6 --file kwinrc --group Plugins --key hyprkwinEnabled true

# Foco que sigue al ratón (1); 0 = clic para enfocar
kwriteconfig6 --file kwinrc --group Windows --key FocusPolicy 1

# Meta+clic izq. = mover, Meta+clic der. = redimensionar (las ventanas tileadas no tienen bordes)
kwriteconfig6 --file kwinrc --group MouseBindings --key CommandAllKey Meta
kwriteconfig6 --file kwinrc --group MouseBindings --key CommandAll1 Move
kwriteconfig6 --file kwinrc --group MouseBindings --key CommandAll3 Resize

# Recargar KWin
qdbus6 org.kde.KWin /KWin reconfigure
```

Si no ves cambios, cierra sesión o recarga el script:

```bash
qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.start
```

## Atajos de teclado

| Atajo | Acción |
|---|---|
| `Meta+Ctrl+←` / `→` / `↑` / `↓` | Mover el foco en esa dirección |
| `Meta+←` / `→` / `↑` / `↓` | Intercambiar la ventana con la vecina en esa dirección |
| `Meta+Ctrl+V` | Alternar ventana flotante |
| `Meta+Shift+T` | Activar/desactivar el tiling |
| `Meta+Ctrl+M` | Minimizar la ventana activa |
| `Meta+Ctrl+Shift+M` | Restaurar la última ventana minimizada |
| `Meta+Ctrl+R` | Reorganizar (retile) las ventanas |
| `Meta`+arrastrar clic izq. | Mover la ventana (las vecinas se reordenan al soltar) |
| `Meta`+arrastrar clic der. | Redimensionar la ventana; las vecinas ceden o ganan espacio en vivo |

#!/usr/bin/env python3
"""Genera los fondos y controles del estilo de Plasma Hatsune con la forma de los widgets.

Uso: python3 src/plasma/generar-fondos.py
Cambia los valores de abajo y vuelve a ejecutarlo; sobrescribe los .svgz.
"""
import gzip
from pathlib import Path

TEMA = Path(__file__).resolve().parent / "desktoptheme" / "hatsune"

OPACIDAD_BORDE = 0.17  # el color del texto, igual que mix(fg, 0.17) en los widgets
OPACIDAD_SOMBRA = 0.45

# nombre: radio, borde, sombra, márgenes del contenido, hueco exterior y extras
FONDOS = {
    "dialogs/background": dict(radio=14, borde=True, sombra=10, margen=4, hueco=0),
    "widgets/tooltip": dict(radio=12, borde=True, sombra=10, margen=4, hueco=0),
    "widgets/panel-background": dict(radio=14, borde=False, sombra=10, margen=4, hueco=0, grueso=8),
    "widgets/background": dict(radio=16, borde=True, sombra=14, margen=14, hueco=8, boton=True),
}

PIEZAS = ("topleft", "top", "topright", "left", "center", "right", "bottomleft", "bottom", "bottomright")
LADOS = ("top", "bottom", "left", "right")
CENTRO = 32  # tamaño de las piezas que se estiran


def rect(x, y, w, h, estilo):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" {estilo}/>'


def cuarto(x, y, r, pieza, estilo):
    """Cuarto de círculo que ocupa el cuadrado r x r situado en (x, y)."""
    d = {
        "topleft": f"M{x + r},{y + r}H{x}A{r},{r} 0 0 1 {x + r},{y}Z",
        "topright": f"M{x},{y + r}V{y}A{r},{r} 0 0 1 {x + r},{y + r}Z",
        "bottomleft": f"M{x + r},{y}V{y + r}A{r},{r} 0 0 1 {x},{y}Z",
        "bottomright": f"M{x},{y}H{x + r}A{r},{r} 0 0 1 {x},{y + r}Z",
    }[pieza]
    return f'<path d="{d}" {estilo}/>'


def arco(x, y, r, pieza, estilo):
    """Borde de 1 px de una esquina."""
    i = r - 1
    d = {
        "topleft": f"M{x},{y + r}A{r},{r} 0 0 1 {x + r},{y}V{y + 1}A{i},{i} 0 0 0 {x + 1},{y + r}Z",
        "topright": f"M{x},{y}A{r},{r} 0 0 1 {x + r},{y + r}H{x + r - 1}A{i},{i} 0 0 0 {x},{y + 1}Z",
        "bottomleft": f"M{x + r},{y + r}A{r},{r} 0 0 1 {x},{y}H{x + 1}A{i},{i} 0 0 0 {x + r},{y + r - 1}Z",
        "bottomright": f"M{x + r},{y}A{r},{r} 0 0 1 {x},{y + r}V{y + r - 1}A{i},{i} 0 0 0 {x + r - 1},{y}Z",
    }[pieza]
    return f'<path d="{d}" {estilo}/>'


def cajas(x0, y0, e):
    """Posición y tamaño de las nueve piezas de un marco con esquinas de lado e."""
    xs = {"left": (x0, e), "": (x0 + e, CENTRO), "right": (x0 + e + CENTRO, e)}
    ys = {"top": (y0, e), "": (y0 + e, CENTRO), "bottom": (y0 + e + CENTRO, e)}
    for pieza in PIEZAS:
        v = next((n for n in ("top", "bottom") if pieza.startswith(n)), "")
        h = next((n for n in ("left", "right") if pieza.endswith(n)), "")
        (x, w), (y, alto) = xs[h], ys[v]
        yield pieza, x, y, w, alto


def marco(prefijo, x0, y0, r, relleno, borde):
    linea = f'class="ColorScheme-Text" style="fill:currentColor;fill-opacity:{OPACIDAD_BORDE}"'
    for pieza, x, y, w, h in cajas(x0, y0, r):
        esquina = pieza.startswith(("top", "bottom")) and pieza.endswith(("left", "right"))
        partes = [cuarto(x, y, r, pieza, relleno) if esquina else rect(x, y, w, h, relleno)]
        if borde and pieza != "center":
            if esquina:
                partes.append(arco(x, y, r, pieza, linea))
            else:
                bx, by, bw, bh = {
                    "top": (x, y, w, 1), "bottom": (x, y + h - 1, w, 1),
                    "left": (x, y, 1, h), "right": (x + w - 1, y, 1, h),
                }[pieza]
                partes.append(rect(bx, by, bw, bh, linea))
        yield f'<g id="{prefijo}{pieza}">{"".join(partes)}</g>'


def paradas(inicio):
    """Transparente bajo la ventana y degradado desde su borde hacia fuera."""
    puntos = [(0, 0), (inicio, 0), (inicio, OPACIDAD_SOMBRA),
              (inicio + (1 - inicio) * 0.4, OPACIDAD_SOMBRA * 0.35), (1, 0)]
    return "".join(f'<stop offset="{o:.4f}" stop-color="#000" stop-opacity="{a:.3f}"/>' for o, a in puntos)


def sombra(x0, y0, r, s):
    e = r + s
    inicio = r / e
    for pieza, x, y, w, h in cajas(x0, y0, e):
        if pieza == "center":
            # Aunque no pinte nada, sin ella KSvg ignora el prefijo "shadow" y
            # vuelve a dibujar el marco normal alrededor (doble borde)
            yield f'<g id="shadow-center">{rect(x, y, w, h, NADA)}</g>'
            continue
        grad = f"s-{pieza}"
        if pieza in LADOS:
            x1, y1, x2, y2 = {
                "top": (x, y + h, x, y), "bottom": (x, y, x, y + h),
                "left": (x + w, y, x, y), "right": (x, y, x + w, y),
            }[pieza]
            defs = (f'<linearGradient id="{grad}" gradientUnits="userSpaceOnUse" '
                    f'x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{paradas(inicio)}</linearGradient>')
        else:
            cx = x + (w if pieza.endswith("left") else 0)
            cy = y + (h if pieza.startswith("top") else 0)
            defs = (f'<radialGradient id="{grad}" gradientUnits="userSpaceOnUse" '
                    f'cx="{cx}" cy="{cy}" r="{e}">{paradas(inicio)}</radialGradient>')
        yield f'{defs}<g id="shadow-{pieza}">{rect(x, y, w, h, f"fill=\"url(#{grad})\"")}</g>'


def pistas(prefijo, tipo, valor, y):
    """Rectángulos invisibles cuyo tamaño le indica a Plasma márgenes y huecos."""
    for i, lado in enumerate(LADOS):
        w, h = (4, valor) if lado in ("top", "bottom") else (valor, 4)
        yield (f'<rect id="{prefijo}hint-{lado}-{tipo}" x="{i * 24}" y="{y}" '
               f'width="{w or 1e-8}" height="{h or 1e-8}" fill="#f0f" fill-opacity="0"/>')


def generar(radio, borde, sombra_, margen, hueco, grueso=0, boton=False):
    # Color de ventana del esquema activo, como en Brisa
    solido = 'class="ColorScheme-Background" style="fill:currentColor"'
    partes = [*marco("", 0, 0, radio, solido, borde)]
    partes += marco("mask-", 100, 0, radio, 'fill="#000"', False)
    partes += sombra(200, 0, radio, sombra_)
    partes += pistas("", "margin", margen, 160)
    partes += pistas("", "inset", hueco, 190)
    partes += pistas("shadow-", "margin", sombra_, 220)
    partes += pistas("shadow-", "inset", hueco or sombra_, 250)
    if grueso:
        partes += pistas("thick-", "margin", grueso, 280)
    if boton:
        pulsado = 'class="ColorScheme-Highlight" style="fill:currentColor;fill-opacity:0.28"'
        partes += marco("toolbutton-pressed-", 0, 310, 8, pulsado, False)
    estilo = ('<style id="current-color-scheme" type="text/css">'
              ".ColorScheme-Text { color:#fcfcfc; } .ColorScheme-Background { color:#202326; }"
              " .ColorScheme-Highlight { color:#3daee9; }</style>")
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="360" height="390">'
            f'<defs>{estilo}</defs>{"".join(partes)}</svg>\n')


def marco_con_hueco(prefijo, x0, y0, r, hueco, relleno, rectas=()):
    """Marco que deja una franja transparente alrededor del relleno."""
    for pieza, x, y, w, h in cajas(x0, y0, r + hueco):
        # La caja invisible conserva el tamaño de la pieza; el relleno queda hacia dentro
        partes = [rect(x, y, w, h, 'fill="#000" fill-opacity="0"')]
        izq = hueco if pieza.endswith("left") else 0
        der = hueco if pieza.endswith("right") else 0
        sup = hueco if pieza.startswith("top") else 0
        inf = hueco if pieza.startswith("bottom") else 0
        x, y, w, h = x + izq, y + sup, w - izq - der, h - sup - inf
        esquina = (pieza.startswith(("top", "bottom")) and pieza.endswith(("left", "right"))
                   and not pieza.startswith(rectas or "-"))
        partes.append(cuarto(x, y, r, pieza, relleno) if esquina else rect(x, y, w, h, relleno))
        yield f'<g id="{prefijo}{pieza}">{"".join(partes)}</g>'


def generar_resaltado(radio=6, hueco=4):
    """widgets/tabbar: resaltado del widget abierto en el panel y pestaña activa."""
    relleno = 'class="ColorScheme-Highlight" style="fill:currentColor"'
    partes = []
    for i, lado in enumerate(("north", "south", "east", "west")):
        prefijo = f"{lado}-active-tab-"
        # En el panel superior (north) las esquinas de abajo van rectas
        rectas = ("bottom",) if lado == "north" else ()
        partes += marco_con_hueco(prefijo, i * 80, 0, radio, hueco, relleno, rectas)
        vertical = lado in ("east", "west")
        for j, borde in enumerate(LADOS):
            margen = 6 if vertical or borde in ("left", "right") else 10
            w, h = (4, margen) if borde in ("top", "bottom") else (margen, 4)
            partes.append(f'<rect id="{prefijo}hint-{borde}-margin" x="{i * 80 + j * 16}" y="60" '
                          f'width="{w}" height="{h}" fill="#f0f" fill-opacity="0"/>')
    estilo = ('<style id="current-color-scheme" type="text/css">'
              ".ColorScheme-Highlight { color:#3daee9; }</style>")
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="320" height="80">'
            f'<defs>{estilo}</defs>{"".join(partes)}</svg>\n')


# --- Controles: botones, selecciones, campos y dock ---
# Los tonos de los widgets: tarjeta = texto al 8 %, realzado = 17 %, seleccionado = acento al 28 %

def tinte(clase, opacidad):
    return f'class="ColorScheme-{clase}" style="fill:currentColor;fill-opacity:{opacidad}"'


NADA = 'fill="#000" fill-opacity="0"'
TARJETA, REALZADO = tinte("Text", 0.08), tinte("Text", 0.17)
SELECCIONADO = tinte("Highlight", 0.28)
ACENTO = tinte("Highlight", 1)


def anillo(prefijo, x0, y0, r, grosor, estilo):
    """Marco hueco: solo el contorno, para el foco del teclado."""
    for pieza, x, y, w, h in cajas(x0, y0, r):
        partes = [rect(x, y, w, h, NADA)]
        if pieza in LADOS:
            bx, by, bw, bh = {
                "top": (x, y, w, grosor), "bottom": (x, y + h - grosor, w, grosor),
                "left": (x, y, grosor, h), "right": (x + w - grosor, y, grosor, h),
            }[pieza]
            partes.append(rect(bx, by, bw, bh, estilo))
        elif pieza != "center":
            i = r - grosor
            d = {
                "topleft": f"M{x},{y + r}A{r},{r} 0 0 1 {x + r},{y}V{y + grosor}A{i},{i} 0 0 0 {x + grosor},{y + r}Z",
                "topright": f"M{x},{y}A{r},{r} 0 0 1 {x + r},{y + r}H{x + r - grosor}A{i},{i} 0 0 0 {x},{y + grosor}Z",
                "bottomleft": f"M{x + r},{y + r}A{r},{r} 0 0 1 {x},{y}H{x + grosor}A{i},{i} 0 0 0 {x + r},{y + r - grosor}Z",
                "bottomright": f"M{x + r},{y}A{r},{r} 0 0 1 {x},{y + r}V{y + r - grosor}A{i},{i} 0 0 0 {x + r - grosor},{y}Z",
            }[pieza]
            partes.append(f'<path d="{d}" {estilo}/>')
        yield f'<g id="{prefijo}{pieza}">{"".join(partes)}</g>'


def margenes(prefijo, valores, x, y):
    """valores: un número, o (izquierda/derecha, arriba/abajo)."""
    lados, arriba = valores if isinstance(valores, tuple) else (valores, valores)
    for i, borde in enumerate(LADOS):
        w, h = (4, arriba) if borde in ("top", "bottom") else (lados, 4)
        yield f'<rect id="{prefijo}hint-{borde}-margin" x="{x + i * 12}" y="{y}" width="{w}" height="{h}" {NADA}/>'


def hoja(estados, extra=()):
    """estados: (prefijo, radio, forma, margen[, borde]). forma es un relleno o ("anillo", estilo)."""
    partes, y = [], 0
    for prefijo, radio, forma, margen, *borde in estados:
        p = f"{prefijo}-" if prefijo else ""
        if isinstance(forma, tuple):
            partes += anillo(p, 0, y, radio, 2, forma[1])
        else:
            partes += marco(p, 0, y, radio, forma, bool(borde))
        partes += margenes(p, margen, 100, y)
        y += 2 * radio + CENTRO + 16
    estilo = ('<style id="current-color-scheme" type="text/css">'
              ".ColorScheme-Text { color:#fcfcfc; } .ColorScheme-Highlight { color:#3daee9; }"
              " .ColorScheme-NegativeText { color:#da4453; }</style>")
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="200" height="{y + 40}">'
            f'<defs>{estilo}</defs>{"".join(partes)}{"".join(extra)}</svg>\n')


def controles():
    foco = ("anillo", ACENTO)
    boton = hoja([
        ("normal", 6, TARJETA, 6, True),
        ("mask-normal", 6, 'fill="#000"', 6),
        ("hover", 6, REALZADO, 0.001),
        ("pressed", 6, SELECCIONADO, 6),
        ("focus", 6, foco, 2),
        ("shadow", 6, NADA, 3),
        ("toolbutton-hover", 6, REALZADO, 4),
        ("toolbutton-pressed", 6, SELECCIONADO, 4),
        ("toolbutton-focus", 6, foco, 2),
    ])
    seleccion = hoja([
        ("normal", 8, NADA, 5),
        ("hover", 8, TARJETA, 5),
        ("selected", 8, SELECCIONADO, 5),
        ("selected+hover", 8, tinte("Highlight", 0.4), 5),
    ])
    campo = hoja([
        ("base", 9, TARJETA, 6, True),
        ("hover", 9, ("anillo", REALZADO), 0.001),
        ("focus", 9, ("anillo", ACENTO), 0.001),
        ("focusframe", 9, foco, 2),
    ], [f'<rect id="hint-focus-over-base" x="150" y="0" width="2" height="2" {NADA}/>'])

    estados = []
    for lado in ("", "north-", "east-", "west-"):
        for nombre, forma in (("normal", NADA), ("hover", REALZADO), ("focus", SELECCIONADO),
                              ("minimized", NADA), ("attention", tinte("NegativeText", 0.4)),
                              ("progress", tinte("Highlight", 0.4))):
            estados.append((lado + nombre, 10, forma, (4, 4 if nombre == "normal" else 3)))
    # Marca de las ventanas agrupadas
    grupos = [f'<rect id="group-expander-{lado}" x="{150}" y="{20 + i * 16}" rx="2" '
              f'width="{12 if lado in ("top", "bottom") else 4}" height="{4 if lado in ("top", "bottom") else 12}" {ACENTO}/>'
              for i, lado in enumerate(LADOS)]

    return {"widgets/button": boton, "widgets/viewitem": seleccion,
            "widgets/lineedit": campo, "widgets/tasks": hoja(estados, grupos)}


def main():
    for nombre, svg in controles().items():
        (TEMA / f"{nombre}.svgz").write_bytes(gzip.compress(svg.encode(), mtime=0))
        print(f"{nombre}.svgz")
    (TEMA / "widgets/tabbar.svgz").write_bytes(gzip.compress(generar_resaltado().encode(), mtime=0))
    print("widgets/tabbar.svgz")
    for nombre, forma in FONDOS.items():
        forma = dict(forma)
        forma["sombra_"] = forma.pop("sombra")
        datos = gzip.compress(generar(**forma).encode(), mtime=0)
        # Las variantes translúcida, sólida y opaca son iguales: el fondo siempre es opaco
        destinos = [TEMA / f"{nombre}.svgz"]
        destinos += [p for v in ("translucent", "solid", "opaque") if (p := TEMA / v / f"{nombre}.svgz").exists()]
        for destino in destinos:
            destino.write_bytes(datos)
            print(destino.relative_to(TEMA))


if __name__ == "__main__":
    main()

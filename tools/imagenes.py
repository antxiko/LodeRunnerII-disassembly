#!/usr/bin/env python3
"""Los dibujos de la web que salen directamente de la ROM: los 50 niveles, el mosaico, las losetas y los moviles.
Uso: imagenes.py CARPETA"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import vdp  # noqa: E402
from PIL import Image  # noqa: E402

P = vdp.PALETA
FONDO = (40, 40, 52)
VISTA = {F.FALSO: F.LADRILLO, F.OCULTA: F.VACIO, F.GUARDIA: F.VACIO, F.JUGADOR: F.VACIO}


def pega(px, x, y, d, color=None):
    for j, f in enumerate(d):
        for i, c in enumerate(f):
            if color is None:
                px[x + i, y + j] = P[c]
            elif c:
                px[x + i, y + j] = color


def nivel(n, secretos=False):
    """El nivel como sale en la pantalla, 256 x 160. Con `secretos`, las trampas y las escaleras escondidas a la vista."""
    im = Image.new("RGB", (256, 160))
    px = im.load()
    a = F.nivel(n)
    for i, t in enumerate(a):
        x, y = i % 32 * 8, i // 32 * 10
        pega(px, x, y, F.dibujo(VISTA.get(t, t)))
        if secretos and t == F.FALSO:
            for k in range(8):
                px[x + k, y + 1 + k] = px[x + 7 - k, y + 1 + k] = P[11]
        if secretos and t == F.OCULTA:
            for j, f in enumerate(F.dibujo(F.ESCALERA)):
                for k, c in enumerate(f):
                    if c == 15:
                        px[x + k, y + j] = P[3]
    for i, t in enumerate(a):                                          # los sprites van una linea mas abajo de su Y
        if t in (F.GUARDIA, F.JUGADOR):
            pega(px, i % 32 * 8, i // 32 * 10, F.objeto(5 if t == F.GUARDIA else 2), P[8] if t == F.GUARDIA else P[15])
    return im


def doble(n):
    """Arriba, como se ve; abajo, lo que esconde."""
    o = Image.new("RGB", (512, 648), FONDO)
    o.paste(nivel(n).resize((512, 320), Image.NEAREST), (0, 0))
    o.paste(nivel(n, True).resize((512, 320), Image.NEAREST), (0, 328))
    return o


def mosaico():
    o = Image.new("RGB", (10 * 260 + 4, 5 * 164 + 4), FONDO)
    for n in range(1, 51):
        o.paste(nivel(n), (4 + (n - 1) % 10 * 260, 4 + (n - 1) // 10 * 164))
    return o


def losetas(cuales, por_fila, esc=4):
    f = (len(cuales) + por_fila - 1) // por_fila
    o = Image.new("RGB", (por_fila * 10 + 2, f * 12 + 2), FONDO)
    px = o.load()
    for k, n in enumerate(cuales):
        pega(px, 2 + k % por_fila * 10, 2 + k // por_fila * 12, F.dibujo(n))
    return o.resize((o.width * esc, o.height * esc), Image.NEAREST)


def figuras(cuales, c, esc=6):
    o = Image.new("RGB", (12 * len(cuales) + 2, 14))
    for k, n in enumerate(cuales):
        pega(o.load(), 2 + 12 * k, 2, F.objeto(n), P[c])
    return o.resize((o.width * esc, o.height * esc), Image.NEAREST)


def main(d):
    os.makedirs(d, exist_ok=True)

    def g(n, im):
        im.convert("P", palette=Image.ADAPTIVE, colors=32).save(os.path.join(d, n + ".png"), optimize=True)
    for n in range(1, 51):
        g("nivel_%02d" % n, doble(n))
        g("nivel_%02d_peq" % n, nivel(n))
    m = mosaico()
    g("niveles", m)
    g("niveles_peq", m.resize((m.width // 2, m.height // 2), Image.BOX))
    g("piezas", losetas([0, 1, 2, 3, 4, 5, 6, 7, 8, 9], 10, 6))
    g("figuras_guardia", figuras(range(2, 20), 8))


if __name__ == "__main__":
    main(sys.argv[1])

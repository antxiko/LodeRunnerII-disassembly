#!/usr/bin/env python3
"""Lo que hay en la ROM de Lode Runner II, leido con las mismas reglas que el juego. Sin dependencias."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "loderunner2.rom"), "rb") as _f:
    ROM = _f.read()


def b(a):
    return ROM[a - 0x4000]


def W(a):
    return b(a) | b(a + 1) << 8


def B(a, n):
    return ROM[a - 0x4000:a - 0x4000 + n]


VACIO, FALSO, LADRILLO, PIEDRA, CUERDA, ESCALERA, OCULTA, ORO, GUARDIA, JUGADOR = range(10)
NIVELES = 50
# 0x58B0: quien hizo cada nivel. "27 ... 47 50" se lee aqui como del 27 al 47, y el 50; los 22 primeros no llevan nombre
AUTORES = {23: "M. NIITANI", 24: "M. NIITANI", 25: "W. ISHIMARU", 26: "S. MIYAKE", 48: "K. OOTANI", 49: "K. OOTANI", 50: "R. TAKIMOTO"}
AUTORES.update({n: "R. TAKIMOTO" for n in range(27, 48)})


def nivel(n):
    """0x72C4: 256 bytes en 0x8E00 + (n - 1) * 256; dos casillas por byte, primero la mitad baja."""
    o = []
    for v in B(0x8E00 + 256 * (n - 1), 256):
        o += [v & 15, v >> 4]
    return o


def cuenta(n):
    m = nivel(n)
    return {k: m.count(k) for k in range(16) if m.count(k)}


def dibujo(n):
    """0x506C: el caracter n en colores del VDP, diez filas de ocho puntos."""
    return [[(q >> 4 if v >> (7 - i) & 1 else q & 15) or 1 for i in range(8)] for v, q in zip(B(0x76A2 + 10 * n, 10), B(0x80A2 + 10 * n, 10))]


def objeto(i):
    """0x40A3: figura de sprite i, ocho de ancho por diez de alto."""
    return [[v >> (7 - k) & 1 for k in range(8)] for v in B(0x772E + 10 * i, 10)]


def guion():
    """0x57A0: (tecla, fila, columna) de la demostracion."""
    o, a = [], 0x57A0
    while b(a):
        o.append(tuple(B(a, 3)))
        a += 3
    return o

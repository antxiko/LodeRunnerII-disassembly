#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS de un ordenador japones de verdad, 32 KB
que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).

    m = Maquina(); m.enciende(); m.empieza(nivel)
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:                                         # una por version: puede haber otra en marcha
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
CICLOS_CUADRO = 228 * 262
TECLAS = {"esc": (7, 2), "return": (7, 7), "espacio": (8, 0), "del": (8, 3), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7)}
TECLAS.update({chr(0x41 + i): (2 + (6 + i) // 8, (6 + i) % 8) for i in range(26)})
TECLAS.update({str(i): (i // 8, i % 8) for i in range(10)})

CUADRO, CUADRO_MENU = 0x4381, 0x696E                                   # las dos interrupciones acaban: sprites, marcador y sonido al dia
VUELTA, EMPIEZA_NIVEL, ESPERA_MANDO, CREDITOS = 0x4182, 0x412D, 0x4160, 0x589E
NIVEL, VIDAS, ORO, GUARDIAS, MAPA = 0xE866, 0xE868, 0xE941, 0xE873, 0xE400


def bios():
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]
    hl = property(lambda s: s.h << 8 | s.l)
    de = property(lambda s: s.d << 8 | s.e)
    bc = property(lambda s: s.b << 8 | s.c)


class Maquina:
    def __init__(self, rom=None):
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        self._veces, self.azar = v("veces", ct.c_int), v("azar", ct.c_int)
        self.azar.value = -1
        self.palanca = v("palanca", ct.c_uint8)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        self.cartucho = v("cartucho", ct.c_uint8 * 0x8000)
        ct.memmove(self.cartucho, (rom or F.ROM)[:0x8000], 0x8000)
        d.prepara()
        self.palanca.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def pw(self, a, v):
        self.mem[a], self.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    def vueltas(self, n, *finales, cual=CUADRO):
        """n cuadros seguidos, sin parar en medio. Devuelve CUADRO, o la de `finales` por la que haya pasado."""
        self._veces.value = n
        self._para[cual] = 2
        self._para[CUADRO_MENU] = 2
        for d in finales:
            self._para[d] = 1
        self.d.corre(20 * n + 200)
        self._para[cual] = self._para[CUADRO_MENU] = 0
        for d in finales:
            self._para[d] = 0
        return self._parado.value if self._parado.value >= 0 else None

    # ------------------------------------------------------------ el teclado y el mando
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def mando(self, *que):
        """El mando del puerto 1."""
        self.palanca.value = 0x3F & ~sum(1 << ("arriba", "abajo", "izquierda", "derecha", "boton1", "boton2").index(q) for q in que)

    # ------------------------------------------------------------ arrancar
    def enciende(self):
        """Hasta la portada, ya pintada."""
        assert self.hasta(F.W(0x4002)) is not None                     # la BIOS encuentra el cartucho y salta a INIT
        ct.memset(self.leido, 0, 65536)                                # el arranque del MSX lee toda la memoria: no cuenta
        ct.memset(self.visto, 0, 65536)
        self._ns.value = 0
        assert self.hasta(0x56A9) is not None

    def toca(self, *t, cuadros=2):
        """Apretar y soltar."""
        self.pulsa(*t)
        self.vueltas(cuadros)
        self.pulsa()
        self.vueltas(14)

    def escribe(self, texto):
        for c in texto:
            self.toca(c)

    def empieza(self, nivel=None, espera=True):
        """De la portada a la partida, con el espacio. `nivel` se escribe en la memoria antes de montarlo."""
        self.pulsa("espacio")
        assert self.hasta(CREDITOS) is not None
        self.pulsa()
        self.cuadros(4)
        self.pulsa("espacio")
        assert self.hasta(EMPIEZA_NIVEL) is not None
        self.pulsa()
        if nivel:
            self.mem[NIVEL] = nivel
        if espera:
            assert self.hasta(ESPERA_MANDO) is not None

    def pasos(self, n, *finales):
        """n vueltas del juego."""
        return self.vueltas(n, *finales, cual=VUELTA)

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def guarda_corto(self):
        b = (ct.c_uint8 * self.d.estado_corto(None, 1))()
        self.d.estado_corto(b, 1)
        return b

    def recupera_corto(self, e):
        self.d.estado_corto(e, 0)

    def recupera(self, e):
        self.d.estado(e, 0)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def puntos(self):
        return self.w(0xE864) * 10000 + self.w(0xE862)

    def casilla(self, col, fila):
        return self.mem[MAPA + 32 * fila + col]

    def pon_corredor(self, col, fila, x=3, y=5):
        """Lo lleva a esa casilla, centrado: la posicion en puntos y la casilla que el juego saca de ella."""
        r = self.mem
        r[0xE801], r[0xE800] = 8 * col + x, 10 * fila + y
        r[0xE803], r[0xE802], r[0xE805], r[0xE804] = col, fila, x, y

    def pon_guardia(self, i, col, fila, oro=0):
        r = self.mem
        r[0xE811 + 2 * i], r[0xE810 + 2 * i] = 8 * col + 3, 10 * fila + 5
        r[0xE81B + 2 * i], r[0xE81A + 2 * i], r[0xE825 + 2 * i], r[0xE824 + 2 * i] = col, fila, 3, 5
        if oro != r[0xE726 + i]:
            r[0xE726 + i] = oro

    def quita_guardias(self, *deja):
        """Los demas no existen: color 0, y lejos."""
        for i in range(5):
            if i not in deja:
                self.mem[0xE85B + i] = 0
                self.mem[0xE810 + 2 * i], self.mem[0xE811 + 2 * i], self.mem[0xE81A + 2 * i], self.mem[0xE81B + 2 * i] = 0xB9, 0x93, 0x12, 0x12

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o


def imagen(indices, ancho=256):
    import vdp
    from PIL import Image
    im = Image.frombytes("P", (ancho, len(indices) // ancho), bytes(indices))
    im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
    return im

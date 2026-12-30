#!/usr/bin/env python3
"""Los seis efectos sacados ejecutando la rutina de cada cuadro (0x69CF y 0x6A19, que es lo que llama la interrupcion) con su
bit puesto en 0xE8A3, sesenta veces por segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py. El juego no tiene musica.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

PEDIDO = 0xE8A3
# (nombre, bit, cuadros hasta soltarlo, o None si acaba solo)
PIEZAS = [("fx_muerte", 0, None), ("fx_lingote", 1, None), ("fx_cavar", 2, None), ("fx_nivel", 3, None), ("fx_caida", 4, 90), ("fx_guardia", 5, None)]
CALLA = [(8, 0)]


class Motor(Msx):
    def __init__(self):
        super().__init__(F.ROM, 0x4000)
        self.escr = []
        self.mem[0xE861] = 4                                           # la velocidad de fabrica: cambia lo que dura el pico
        self.llama(0x69FE)

    def _bios(self):
        if self.pc == 0x0093:
            self.escr.append((self.a & 15, self.e))
        super()._bios()

    def cuadro(self):
        self.escr = []
        self.llama(0x69CF)
        self.llama(0x6A19)
        return self.escr


def captura(bit, corte=None):
    m = Motor()
    m.mem[PEDIDO] = 1 << bit
    out = []
    while m.mem[PEDIDO]:
        out.append(m.cuadro())
        if len(out) == corte:
            m.mem[PEDIDO] = 0
        assert len(out) < 2000, bit
    out.append(m.cuadro())
    return out


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, bit, corte in PIEZAS:
        c = captura(bit, corte)
        assert not ps.sonido_mudo(c), n
        t = [v for q in c for r, v in q if r == 0]
        print("%-12s bit %d %4d cuadros, %.2f s, tonos %s" % (n, bit, len(c), len(c) / 60, [hex(x) for x in t[:3] + t[-2:]]), flush=True)
        ps.a_mp3(ps.sintetiza([[(1, 0), (0, 0), (8, 0)]] + c + [CALLA] + [[]] * 20, 60, {7: 0xBE}), os.path.join(carpeta, n + ".mp3"))


if __name__ == "__main__":
    mp3s(sys.argv[1])

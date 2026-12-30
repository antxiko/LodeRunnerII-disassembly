#!/usr/bin/env python3
"""Los GIF y las pantallas de la web: el cartucho ejecutado, con el estado puesto en la memoria para llegar antes a cada escena.
Uso: escenas.py CARPETA_GIF CARPETA_IMAGENES [nombre...]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import json

import formatos as F  # noqa: E402
from maquina import CREDITOS, CUADRO, CUADRO_MENU, EMPIEZA_NIVEL, ESPERA_MANDO, GUARDIAS, NIVEL, ORO, VIDAS, VUELTA, Maquina, imagen  # noqa: E402

M = Maquina()
M.enciende()
E0 = M.guarda()
MED = {}
MS = 1000 / 59.92                                                      # el cuadro del MSX japones


def pantalla(ruta):
    imagen(M.indices()).resize((512, 384), 0).save(ruta)


class Graba:
    def __init__(self, nombre, recorte=None, esc=2, cada=5, sprites=True):
        self.n, self.r, self.e, self.c, self.s, self.t = nombre, recorte, esc, cada, sprites, []

    def foto(self):
        im = imagen(M.indices(self.s))
        if self.r:
            im = im.crop(self.r)
        im = im.resize((im.width * self.e, im.height * self.e), 0)
        if self.t and self.t[-1][1].tobytes() == im.tobytes():
            return
        self.t.append((M.cuadro, im))

    def cuadros(self, n, *finales):
        """n cuadros, una foto cada `cada`. Si pasa por una de `finales`, lo devuelve."""
        fin = M.cuadro + n
        while M.cuadro < fin:
            self.foto()
            q = M.hasta(*finales, tope=self.c) if finales else M.cuadros(self.c)
            if q is not None:
                return q
        return None

    def pulsa(self, n, *t):
        M.pulsa(*t)
        q = self.cuadros(n)
        M.pulsa()
        return q

    def guarda(self, carpeta, pausa=60):
        fin = M.cuadro + pausa
        cs = [round(t * MS / 10) for t, _ in self.t] + [round(fin * MS / 10)]
        d = [max(2, b - a) * 10 for a, b in zip(cs, cs[1:])]
        ims = [i for _, i in self.t]
        ims[0].save(os.path.join(carpeta, self.n + ".gif"), save_all=True, append_images=ims[1:], duration=d, loop=0, optimize=False, disposal=1)
        print(self.n, len(ims), "fotos", sum(d) / 1000, "s", os.path.getsize(os.path.join(carpeta, self.n + ".gif")) // 1024, "KB", flush=True)


def en_marcha(n, limpio=True):
    """La partida empezada en ese nivel; con `limpio`, sin guardias."""
    M.recupera(E0)
    M.empieza(n)
    M.pulsa("espacio")
    M.hasta(VUELTA)
    M.pulsa()
    if limpio:
        M.quita_guardias()
    return M


def toca(g, *t, n=6, luego=14):
    g.pulsa(n, *t)
    return g.cuadros(luego)


def suelo(col, fila, deja=()):
    m = en_marcha(1, False)
    m.quita_guardias(*deja)
    m.pon_corredor(col, fila)
    m.pasos(2)
    return m


PISO = (120, 100, 216, 160)                                            # abajo, a la derecha del nivel 1


def portada(c, d):
    M.recupera(E0)
    M.vueltas(30)
    pantalla(os.path.join(d, "portada.png"))
    im = imagen(M.indices()).crop((8, 4, 256, 84))
    im.resize((im.width * 2, im.height * 2), 0).save(os.path.join(d, "logotipo.png"))
    M.pulsa("espacio")
    M.hasta(CREDITOS)
    M.pulsa()
    M.cuadros(4)
    pantalla(os.path.join(d, "creditos.png"))


def demo(c, d):
    M.recupera(E0)
    M.hasta(0x56C4)
    g = Graba("demostracion", cada=5)
    q = g.cuadros(9000, 0x40CD, 0x40FE)
    MED["demostracion"] = dict(ganada=q == 0x40CD, cuadros=M.cuadro - g.t[0][0], puntos=M.puntos())
    g.cuadros(90)
    g.guarda(c)


def espiral(c, d):
    M.recupera(E0)
    M.empieza(23, espera=False)
    M.hasta(0x531D)
    g = Graba("espiral", cada=2)
    g.cuadros(400, ESPERA_MANDO)
    g.cuadros(40)
    g.guarda(c, 20)


def corre(c, d):
    suelo(12, 14)
    g = Graba("corre", (88, 100, 200, 160), 3)
    g.pulsa(70, "derecha")
    g.pulsa(70, "izquierda")
    g.guarda(c, 5)


def escalera(c, d):
    suelo(5, 6)
    g = Graba("escalera", (8, 10, 96, 90), 3)
    g.pulsa(90, "arriba")
    g.pulsa(90, "abajo")
    g.guarda(c, 5)


def cuerda(c, d):
    suelo(13, 3)
    g = Graba("cuerda", (88, 10, 184, 90), 3)
    g.pulsa(70, "derecha")
    g.pulsa(30, "izquierda")
    g.cuadros(15)
    g.pulsa(6, "abajo")
    g.cuadros(90)
    g.guarda(c)


def cava(c, d):
    suelo(22, 14)
    g = Graba("cava", (136, 100, 232, 160), 3)
    g.cuadros(10)
    g.pulsa(6, "Z")
    g.cuadros(70)
    g.pulsa(6, "X")
    g.cuadros(70)
    M.mem[0xE600] = M.mem[0xE603] = 26
    g.cuadros(150)
    g.guarda(c)


def trampa(c, d):
    for n in range(1, 51):
        a = F.nivel(n)
        v = lambda x, y: a[32 * y + x]  # noqa: E731
        s = [(x, y) for y in range(1, 14) for x in range(5, 27) if v(x, y) == 1 and v(x, y - 1) == v(x - 1, y - 1) == v(x - 2, y - 1) == v(x, y + 1) == 0 and v(x - 1, y) in (2, 3) and v(x - 2, y) in (2, 3)]
        if s:
            break
    x, y = s[0]
    m = en_marcha(n)
    m.pon_corredor(x - 2, y - 1)
    m.pasos(1)
    y0 = min(max(0, 10 * y - 40), 90)
    g = Graba("falso", (8 * x - 60, y0, 8 * x + 52, y0 + 70), 3)
    g.cuadros(20)
    g.pulsa(40, "derecha")
    g.cuadros(60)
    MED["falso"] = [n, x, y]
    g.guarda(c)


def atrapa(nombre, aplasta, c):
    m = suelo(22, 14, (0,))
    m.mem[0xE717] = 0
    m.pon_guardia(0, 15, 14, 1)
    m.azar.value = 0x7F
    g = Graba(nombre, (0, 0, 256, 192) if aplasta else (104, 100, 232, 160), 2 if aplasta else 3)
    g.pulsa(6, "Z")
    for _ in range(80):
        if m.mem[0xE717] > 1:
            break
        g.cuadros(5)
    assert m.mem[0xE717] > 1
    p = m.puntos()
    if aplasta:
        m.mem[0xE600] = 40
        m.azar.value = 5
        g.cuadros(420)
        MED["aplastado"] = m.puntos() - p
    else:
        g.cuadros(40)
        g.pulsa(110, "izquierda")
        g.cuadros(250)
    m.azar.value = -1
    g.guarda(c)


def atrapado(c, d):
    atrapa("guardia_atrapado", False, c)


def aplastado(c, d):
    atrapa("guardia_aplastado", True, c)


def escondidas(c, d):
    m = en_marcha(1)
    a = F.nivel(1)
    k = next(i for i, t in enumerate(a) if t == F.ORO and a[i - 32] == F.VACIO)
    for i in range(512):
        if m.mem[0xE400 + i] == 7 and i != k:
            m.mem[0xE400 + i] = 0
            for j in range(10):
                yy = 10 * (i // 32) + j
                for b in (0, 0x2000):
                    m.vram[b + (yy // 8) * 256 + 8 * (i % 32) + yy % 8] = 0
    m.mem[ORO], m.mem[ORO + 1] = 1, 0
    m.pon_corredor(k % 32, k // 32 - 1)
    m.pasos(1)
    g = Graba("escaleras_escondidas", cada=5)
    g.cuadros(110)
    assert m.w(ORO) == 0xFFFF
    h = next(i for i, t in enumerate(a) if t == F.OCULTA and i < 32)
    m.pon_corredor(h, 2)
    m.pasos(1)
    p, v = m.puntos(), m.mem[VIDAS]
    M.pulsa("arriba")
    assert g.cuadros(900, 0x4214) is not None
    MED["nivel_hecho"] = dict(puntos=m.puntos() - p, vidas=[v, m.mem[VIDAS]], nivel=m.mem[NIVEL])
    M.pulsa()
    g.cuadros(60)
    g.guarda(c)


def muere(c, d):
    m = suelo(16, 14, (0,))
    m.pon_guardia(0, 23, 14)
    g = Graba("muere", cada=4)
    g.cuadros(300, 0x42DC)
    g.cuadros(400, ESPERA_MANDO)
    g.guarda(c)


def game_over(c, d):
    m = suelo(16, 14, (0,))
    m.mem[VIDAS] = 1
    m.mem[0xE862], m.mem[0xE863] = 0xD2, 0x04
    m.pon_guardia(0, 18, 14)
    m.hasta(0x421F, tope=900)
    g = Graba("game_over", cada=6)
    g.cuadros(6 * 26)
    g.guarda(c, 6)
    m.hasta(0x4243, tope=3000)
    m.vueltas(3)
    pantalla(os.path.join(d, "record.png"))


def mandatos(c, d):
    m = en_marcha(2)
    m.pasos(5)
    g = Graba("mandatos", cada=4)
    toca(g, "esc", luego=40)
    pantalla(os.path.join(d, "mandatos.png"))
    v = m.mem[VIDAS]
    toca(g, "I", luego=20)
    MED["tecla_I"] = m.mem[VIDAS] - v
    n = m.mem[NIVEL]
    g.pulsa(6, "N")
    g.cuadros(400, 0x4158)
    g.cuadros(30)
    MED["tecla_N"] = [n, m.mem[NIVEL]]
    g.guarda(c)


def a_niveles(n=2):
    m = en_marcha(n)
    m.pasos(3)
    m.toca("esc", cuadros=6)
    m.vueltas(20)
    m.toca("C", cuadros=6)
    m.vueltas(40)
    return m


def niveles(c, d):
    m = a_niveles()
    pantalla(os.path.join(d, "pantalla_niveles.png"))
    g = Graba("mirar_niveles", cada=6)
    for _ in range(5):
        toca(g, "derecha", luego=30)
    g.guarda(c)


def nishimoto(c, d):
    a_niveles()
    g = Graba("nishimoto", (0, 144, 256, 192), 3, cada=2)
    g.cuadros(60)
    M.pulsa("esc", "return")
    M.teclas[7] &= ~0x10 & 0xFF                                        # y STOP, que va en la misma fila
    M.hasta(0x6B8A, tope=200)
    M.vueltas(2)
    g.foto()
    im = imagen(M.indices()).crop((152, 176, 256, 192))
    im.resize((im.width * 4, im.height * 4), 0).save(os.path.join(d, "nishimoto.png"))
    M.pulsa()
    g.cuadros(120)
    g.guarda(c)


def teclea(g, t):
    for x in t:
        toca(g, x, luego=16)


def editor(c, d):
    """Un nivel de verdad, hecho y jugado con las teclas."""
    m = a_niveles()
    g = Graba("editor", cada=6)
    toca(g, "E", luego=120)
    pantalla(os.path.join(d, "editor.png"))
    g.pulsa(10, "M")                                                    # en memoria
    g.cuadros(20)
    assert m.mem[0xE947] == 0xFF
    for _ in range(6):
        toca(g, "abajo", n=4, luego=8)
    for x in "2222222222":
        toca(g, x, n=4, luego=8)
        toca(g, "derecha", n=4, luego=8)
    toca(g, "arriba", n=4, luego=8)
    for x in ("izquierda", "7", "izquierda", "8", "izquierda", "izquierda", "izquierda", "izquierda", "izquierda", "9"):
        toca(g, x, n=4, luego=8)
    toca(g, "S", luego=30)
    teclea(g, "051")
    toca(g, "return", luego=140)
    MED["editor_guardado"] = sum(1 for i in range(256) if m.mem[0xEA00 + i])
    toca(g, "R", luego=120)
    toca(g, "P", luego=20)
    g.cuadros(500, ESPERA_MANDO)
    g.pulsa(60, "derecha")
    g.cuadros(60)
    MED["editor_jugado"] = m.mem[NIVEL]
    g.guarda(c)


def maestro(c, d):
    """Guardar encima de uno de fabrica no se puede."""
    m = a_niveles()
    g = Graba("x")
    toca(g, "E", luego=120)
    g.pulsa(10, "S")
    g.cuadros(30)
    teclea(g, "005")
    m.pulsa("return")
    MED["aviso_de_fabrica"] = m.hasta(0x72C1, tope=600) == 0x72C1
    m.pulsa()
    a = m.cuadro
    im = imagen(m.indices()).crop((0, 158, 256, 192))
    im.resize((im.width * 2, im.height * 2), 0).save(os.path.join(d, "nivel_de_fabrica.png"))
    m.hasta(0x6651, tope=600)
    MED["cuadros_que_dura_el_aviso"] = m.cuadro - a


def despues_del_50(c, d):
    m = en_marcha(50)
    m.mem[ORO], m.mem[ORO + 1] = 0xFF, 0xFF
    m.pon_corredor(2, 0)
    m.pasos(1)
    M.visto[0x6EAD] = 0
    m.vueltas(900)
    MED["tras_el_50"] = dict(sin_jugador=int(M.visto[0x6EAD]), nivel=m.mem[NIVEL])
    pantalla(os.path.join(d, "despues_del_50.png"))


def tecla_f(c, d):
    m = a_niveles()
    n = sum(1 for i in range(512) if m.mem[0xE400 + i])
    m.toca("F", cuadros=8)
    m.cuadros(1)
    MED["tecla_F"] = dict(antes=n, en_blanco=int(M.visto[0x6B72]))


ESCENAS = (portada, demo, espiral, corre, escalera, cuerda, cava, trampa, atrapado, aplastado, escondidas, muere, game_over, mandatos, niveles, nishimoto, editor, maestro, despues_del_50, tecla_f)

if __name__ == "__main__":
    import traceback
    for e in ESCENAS:
        if len(sys.argv) < 4 or e.__name__ in sys.argv[3:]:
            try:
                e(sys.argv[1], sys.argv[2])
            except Exception:
                print("FALLA", e.__name__, traceback.format_exc()[-300:])
    MUERTO = {0x50CA: 28, 0x591A: 10, 0x6E7C: 22, 0x71F5: 167}
    MED["pisado_del_codigo_muerto"] = sum(M.visto[a + i] for a, n in MUERTO.items() for i in range(n))
    MED["leido_moo_niitani"] = sum(M.leido[a] for a in range(0x685F, 0x6873))
    MED["leido_textos_viejos"] = sum(M.leido[a] for r in (range(0x75AD, 0x75D3), range(0x75E9, 0x75F3)) for a in r)
    if len(sys.argv) < 4:
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "work", "medidas.json"), "w", encoding="utf-8") as f:
            json.dump(MED, f, indent=1)
    print(json.dumps(MED))

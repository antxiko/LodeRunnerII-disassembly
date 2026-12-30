"""El cartucho ejecutado. Hace falta la BIOS (MSX_BIOS) y Pillow; las medidas largas salen de work/medidas.json, que escribe tools/escenas.py."""
import json
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import imagenes as I  # noqa: E402
from maquina import Maquina  # noqa: E402

with open(os.path.join(RAIZ, "work", "medidas.json"), encoding="utf-8") as _f:
    M = json.load(_f)


class Juego(unittest.TestCase):
    def test_los_cincuenta_niveles(self):
        m = Maquina()
        m.enciende()
        ini = m.guarda()
        for n in range(1, 51):
            m.recupera(ini)
            m.empieza(n)
            v, a = m.indices(False), F.nivel(n)
            mal = 0
            for i, t in enumerate(a):
                for j, f in enumerate(F.dibujo(I.VISTA.get(t, t))):
                    p = (i // 32 * 10 + j) * 256 + i % 32 * 8
                    mal += v[p:p + 8] != bytes(f)
            self.assertEqual(mal, 0, n)

    def test_la_demostracion(self):
        self.assertTrue(M["demostracion"]["ganada"])

    def test_los_puntos(self):
        self.assertEqual((M["nivel_hecho"]["puntos"], M["aplastado"]), (2200, 75))
        self.assertEqual(M["nivel_hecho"]["vidas"][1] - M["nivel_hecho"]["vidas"][0], 1)

    def test_los_mandatos(self):
        self.assertGreater(M["tecla_I"], 0)
        self.assertEqual(M["tecla_N"], [2, 3])

    def test_el_editor(self):
        self.assertEqual((M["editor_jugado"], M["aviso_de_fabrica"]), (51, True))
        self.assertGreater(M["editor_guardado"], 0)

    def test_no_hay_final(self):
        self.assertEqual(M["tras_el_50"], {"sin_jugador": 1, "nivel": 1})

    def test_lo_que_no_se_lee(self):
        self.assertEqual((M["pisado_del_codigo_muerto"], M["leido_moo_niitani"], M["leido_textos_viejos"]), (0, 0, 0))


if __name__ == "__main__":
    unittest.main()

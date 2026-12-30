"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


ASM, NOTAS = lee("src", "loderunner2.asm"), lee("src", "loderunner2.notes")
INS = [(int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1).strip()), ";" in m.group(3))
       for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
POR_DIR = {a: t for a, t, _ in INS}
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha256(F.ROM).hexdigest(), "5291513f875f71149e0c4e48fb37052f9e8a97e2c06b85a660b0712e96aa0d23")
        self.assertEqual((F.ROM[:2], F.W(0x4002)), (b"AB", 0x4004))

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertEqual(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?L_[0-9A-F]{4}", ASM), [])

    def test_notas_en_su_sitio(self):
        donde = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)]
        self.assertEqual([hex(d) for d in donde if d not in POR_DIR], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        t = json.loads(lee("work", "loderunner2.trace.json"))
        dueno = bytearray(0x8000)
        for k, a, b in t["blocks"]:
            if k == "c":
                dueno[a - 0x4000:b - 0x4000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x4000:b - 0x4000]), hex(a))
            dueno[a - 0x4000:b - 0x4000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_nadie_llama(self):
        """Ninguna instruccion nombra estas direcciones."""
        for d in (0x50CA, 0x591A, 0x6E7C, 0x71F5, 0x7231, 0x685F, 0x75AD, 0x75C2, 0x75E9):
            quien = [hex(a) for a, t, _ in INS if "0%04xh" % d in t]
            self.assertEqual([a for a in quien if not 0x71F5 <= int(a, 16) < 0x729C], [], hex(d))

    def test_las_tres_teclas(self):
        """0x6A47: siete entradas de cuatro bytes; la quinta pide ESC, STOP y RETURN a la vez."""
        self.assertEqual((F.B(0x6A57, 2), F.W(0x6A59)), (b"\x6B\x07", 0x6B7A))
        self.assertEqual(0xFF & ~0x6B, 1 << 2 | 1 << 4 | 1 << 7)
        self.assertEqual((POR_DIR[0x6B7A], F.B(0x761F, 11)), ("ld hl,0761fh", b"/NISHIMOTO/"))

    def test_la_firma(self):
        self.assertEqual(F.B(0x685B, 24), b"LR][MOO.NIITANI.COPMPILE")
        self.assertEqual([POR_DIR[a] for a in (0x67CE, 0x67D4)], ["ld hl,0685bh", "ld bc,00004h"])   # solo cuatro letras

    def test_los_creditos(self):
        t = F.B(0x58B0, 0x6A)
        for n in (b"M\0NIITANI", b"W\0ISHIMARU", b"S\0MIYAKE", b"K\0OOTANI", b"R\0TAKIMOTO"):
            self.assertIn(n, t)

    def test_los_niveles(self):
        for n in range(1, 51):
            c = F.cuenta(n)
            self.assertEqual(c[9], 1, n)
            self.assertTrue(1 <= c[8] <= 5, n)
            self.assertTrue(set(c) <= set(range(10)), n)

    def test_sin_restos_de_otros(self):
        for r in [("src", "loderunner2.notes"), ("Makefile",), ("LICENSE",)] + [("tools", x) for x in ("escenas.py", "imagenes.py", "maquina.py", "sonidos.py", "formatos.py")]:
            t = lee(*r).lower()
            for x in ("hal lab", "swing", "edificio", "dragon", "butamaru", "consola", "hustle", "championship"):
                self.assertNotIn(x, t, r)


if __name__ == "__main__":
    unittest.main()

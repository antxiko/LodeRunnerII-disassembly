# Lode Runner II - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Lode Runner II** (Compile / Sony, 1985) para MSX, un cartucho de 32 KB.

- **100 %** del binario explicado: 12.369 bytes de código y 20.399 de datos con nombre; ni un byte sin asignar.
- **40,2 %** de las instrucciones comentadas, 733 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los 50 niveles enteros, con sus ladrillos falsos y sus escaleras escondidas: [LOS NIVELES](docs/es/LOS-NIVELES.md).
- El nombre que sale con tres teclas a la vez y la firma que no lee nadie: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/LodeRunnerII-disassembly/es/>
(en inglés: <https://antxiko.github.io/LodeRunnerII-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `loderunner2.rom` (sha1 `4b04574b...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).

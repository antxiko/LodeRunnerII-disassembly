# Por dentro

| | |
|---|---|
| Bytes explicados | 32.768, el 100 % |
| Código | 12.369 bytes |
| Datos | 20.399 bytes |
| Instrucciones | 6.243 |
| Comentadas | 2.512, el 40,2 % |
| Rutinas y etiquetas | 733 |
| sha1 del volcado | `4b04574b3b71958664ac730987c4c8ebedeba890` |

El listado reensambla en **el mismo cartucho, byte a byte**.

## Un nivel en 256 bytes

16 filas de 32 casillas, **dos casillas por byte**. Sin comprimir. Los 50 ocupan 12.800 bytes, más de un tercio del cartucho.

## Casillas de diez líneas

La pantalla del MSX va en piezas de 8 por 8, y estas casillas miden **8 por 10**. Para eso el juego numera todas las piezas seguidas y trata la pantalla como un dibujo. Así caben 16 filas de nivel y tres de marcador.

## La espiral

![la espiral](../imagenes/espiral.gif)

El nivel ya está dibujado entero antes de verse. Lo que hace la espiral es ir enseñando las piezas, una a una.

## Seis sprites donde caben cuatro

El MSX solo pinta cuatro sprites en la misma línea. Aquí, en cada cuadro se empieza por uno distinto: si coinciden cinco, parpadean todos un poco en vez de faltar siempre el mismo.

## El azar

Sale del registro R del procesador, que cambia con cada instrucción. Decide si un guardia coge el oro, si lo suelta y en qué columna reaparece.

## La demostración

No es una grabación: el juego se juega de verdad. Lleva una lista de órdenes del estilo de «a la derecha hasta la fila 11, columna 18».

## Algunas rutinas

| | |
|---|---|
| `bucle_partida` (0x4182) | una vuelta de la partida |
| `cae_o_no` (0x46BA) | si se cae o no |
| `cava_a_la_derecha` (0x47B9) | cavar |
| `cierra_huecos` (0x4AB8) | los huecos que se cierran |
| `pinta_dibujo` (0x506C) | pintar una casilla |
| `abre_en_espiral` (0x531D) | la espiral |
| `guardia_por_turno` (0x5B07) | un guardia |
| `hacia_donde` (0x6116) | cómo decide un guardia |
| `editor_pinta` (0x6613) | el editor |
| `graba_en_cinta` (0x67C9) | grabar en cinta |
| `sonido` (0x69CF) | el sonido |
| `nishimoto` (0x6B7A) | NISHIMOTO |
| `desempaqueta` (0x72C4) | sacar un nivel de la ROM |

## Qué se ha comprobado

- Los 50 niveles, dibujados desde la ROM y comparados con la pantalla del cartucho en marcha: **0 puntos distintos**.
- La demostración, entera, hasta ganar.
- Un nivel hecho en el editor, guardado en memoria y jugado, con el teclado.
- En las demás escenas se escribió en la memoria lo que dice cada una.
- **No** hemos probado la cinta, ni jugado los 50 niveles: no sabemos si todos tienen solución.

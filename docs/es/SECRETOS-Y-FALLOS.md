# Secretos y fallos

## NISHIMOTO

En la pantalla de niveles, pulsa **ESC, STOP y RETURN a la vez**. Abajo a la derecha sale un nombre:

![NISHIMOTO](../imagenes/nishimoto.png)

![las tres teclas](../imagenes/nishimoto.gif)

Está puesto a propósito: es una entrada más en la lista de teclas de esa pantalla, con su propia rutina (`nishimoto`, 0x6B7A). Quién es Nishimoto no lo dice. No está entre los cinco de los créditos.

**Comprobado** con las teclas.

## MOO.NIITANI.COPMPILE

Cuando grabas un nivel en cinta, el juego escribe primero una marca de cuatro letras: `LR][`, Lode Runner dos. En el cartucho, **pegado a esa marca**, hay más texto (0x685F):

    MOO.NIITANI.COPMPILE

Es Moo Niitani, y Compile con una P de más. **No lo lee nadie**: al grabar se copian solo las cuatro primeras letras. Así que ni sale en pantalla ni llega a la cinta.

**Comprobado:** en todo lo que hemos ejecutado, el programa no lo ha leído ni una vez.

## Otra tecla que no se anuncia

En la pantalla de niveles, la **F** borra el mapa que se está viendo (`niveles_borrar`, 0x6B72). Ningún rótulo la menciona. El nivel del cartucho no se pierde.

## No hay final

![después del 50](../imagenes/despues_del_50.png)

Al pasar el nivel 50, el juego busca el 51. Está vacío, así que **te deja en la pantalla de niveles, en el 1**. Sin felicitaciones.

Si has hecho un 51 con el editor, la partida sigue ahí.

**Comprobado**, poniendo el nivel 50 como acabado en la memoria.

## El oro que borra una cuerda

Un guardia atrapado suelta su oro en la casilla de encima **sin mirar qué hay**. Si era una cuerda o una escalera, desaparece, y al coger el oro queda aire. Está leído en el código (`suelta_el_oro`, 0x5CEA). En su hermano, [*Championship Lode Runner*](https://antxiko.github.io/ChampionshipLodeRunner-disassembly/es/), lo vimos pasar.

## Cosas de una versión anterior

Dentro queda **otra manera de acabar la partida** que nadie llama (0x71F5), con mensajes que no se ven nunca:

| | |
|---|---|
| TAPE NO READY | La cinta no está lista |
| RESET WRITE PROTECT | Quita la protección contra escritura |
| NOT LEVEL | No es un nivel |

El segundo no pega con una cinta corriente. Quizá pensaban en otro sitio donde guardar.

También hay tres rutinas anuladas, que vuelven sin hacer nada. En una se ve cómo: le pusieron la orden de volver delante, y detrás sigue lo que hacía (0x729C).

## Los volcados

- **El de esta web** está marcado como bueno en las colecciones.
- **Uno con los botones del mando cambiados**: son dos bytes.
- **Otro con seis bytes distintos**, sueltos por los niveles y los dibujos.
- **Dos disquetes** con el mismo programa y un cargador.
- **Una cinta de una revista italiana**, *C16-MSX*, que lo vendía con el nombre de *Runner*.
- **Una cinta brasileña**. No la hemos podido comparar: no coincide ni un trozo, quizá porque va comprimida.

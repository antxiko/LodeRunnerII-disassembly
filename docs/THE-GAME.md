# The game

![the title screen](imagenes/portada.png)

Each level is one fixed screen full of gold and guards. You have to take **all the gold** and leave **through the very top**.

You do not jump or shoot. All you do is **dig a hole** to your left or to your right.

![the demo](imagenes/demostracion.gif)

*The game's own demo, whole: level 2 in about a hundred seconds.*

## The keys

| | Keyboard | Joystick |
|---|---|---|
| move | the cursor keys | the stick |
| dig to the left | **Z** | button 1 |
| dig to the right | **X** | button 2 |
| stand still | space bar | let go |
| the commands | **ESC** | |

When a level appears your runner blinks, and nothing moves until you press something.

## Moving

![walking](imagenes/corre.gif)

![the ladder](imagenes/escalera.gif)

![the rope](imagenes/cuerda.gif)

*No guards.*

You let go of a rope with **down**. A fall does no harm, however high, but while falling you can do nothing.

## Digging

![digging](imagenes/cava.gif)

*No guards. The holes were made to close early by writing to memory.*

You can only dig in **brick**, not in smooth stone, and the square above has to be empty. The hole closes by itself after a while. If it catches you inside, you lose a man.

## What fools you

**The false brick** looks like all the others, but you fall through it.

![the false brick](imagenes/falso.gif)

*Level 7, no guards.*

**The hidden ladder** cannot be seen. It comes out when you take the last gold, and it is nearly always the way out.

![the hidden ladders](imagenes/escaleras_escondidas.gif)

*Level 1. Only one piece of gold was left, and then the runner was moved near the exit.*

![the pieces](imagenes/piezas.png)

*Empty, false brick, brick, stone, rope, ladder, hidden ladder, gold, guard and you. This is how the editor shows them.*

## The points

| | |
|---|---|
| A piece of gold | 250 |
| A guard falls into a hole | 75 |
| The hole closes on him | another 75 |
| A level cleared | 2,200 and **one more man** |

## The men

You start with five. When you lose one, the level starts again from scratch.

![caught](imagenes/muere.gif)

![game over](imagenes/game_over.gif)

Then comes the high score. It is gone when you switch off.

![the high score](imagenes/record.png)

*With a score put in by hand.*

## The commands

**ESC** in the middle of a game stops it and shows three lines:

![the commands](imagenes/mandatos.png)

| | |
|---|---|
| **A** | you give up: one man less |
| **L**, **H** | slower, faster |
| **I** | **one more man, free** |
| **N** | **on to the next level** |
| **S** | sound on and off |
| **C** | the level screen |
| **ESC** | carry on |

In other words, the game comes with its cheats built in. Hold **I** down and they climb on their own, up to 99.

![adding men and skipping a level](imagenes/mandatos.gif)

## The level screen

![the level screen](imagenes/pantalla_niveles.png)

The **cursor keys** go from level to level, **R** lets you type a number, **P** plays and **E** opens [the editor](THE-EDITOR.html).

![looking through the levels](imagenes/mirar_niveles.gif)

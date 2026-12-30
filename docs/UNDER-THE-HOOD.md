# Under the hood

| | |
|---|---|
| Bytes explained | 32,768, 100% |
| Code | 12,369 bytes |
| Data | 20,399 bytes |
| Instructions | 6,243 |
| Commented | 2,512, 40.2% |
| Routines and labels | 733 |
| sha1 of the dump | `4b04574b3b71958664ac730987c4c8ebedeba890` |

The listing reassembles into **the same cartridge, byte for byte**. Its comments and names are in Spanish.

## A level in 256 bytes

16 rows of 32 squares, **two squares per byte**. No compression. The 50 of them take up 12,800 bytes, more than a third of the cartridge.

## Squares ten lines high

The MSX screen is made of 8 by 8 pieces, and these squares are **8 by 10**. To manage it, the game numbers all the pieces in order and treats the screen as a drawing. That way 16 rows of level and three of score fit.

## The spiral

![the spiral](imagenes/espiral.gif)

The level is fully drawn before you see it. What the spiral does is show the pieces, one by one.

## Six sprites where four fit

The MSX only draws four sprites on the same line. Here each frame starts with a different one: when five coincide, they all flicker a little instead of the same one always missing.

## Chance

It comes from the processor's R register, which changes with every instruction. It decides whether a guard picks up the gold, whether he drops it and in which column he comes back.

## The demo

It is not a recording: the game is really being played. It carries a list of orders along the lines of "right until row 11, column 18".

## Some routines

| | |
|---|---|
| `bucle_partida` (0x4182) | one turn of the game |
| `cae_o_no` (0x46BA) | whether you fall |
| `cava_a_la_derecha` (0x47B9) | digging |
| `cierra_huecos` (0x4AB8) | holes closing |
| `pinta_dibujo` (0x506C) | drawing a square |
| `abre_en_espiral` (0x531D) | the spiral |
| `guardia_por_turno` (0x5B07) | one guard |
| `hacia_donde` (0x6116) | how a guard decides |
| `editor_pinta` (0x6613) | the editor |
| `graba_en_cinta` (0x67C9) | saving to tape |
| `sonido` (0x69CF) | the sound |
| `nishimoto` (0x6B7A) | NISHIMOTO |
| `desempaqueta` (0x72C4) | getting a level out of the ROM |

## What has been checked

- All 50 levels, drawn from the ROM and compared with the screen of the running cartridge: **0 pixels of difference**.
- The demo, whole, until it wins.
- A level made in the editor, saved to memory and played, from the keyboard.
- In the other scenes, what each one says was written to memory.
- We have **not** tried the tape, nor played all 50 levels: we do not know whether every one can be solved.

# Secrets and bugs

## NISHIMOTO

On the level screen, press **ESC, STOP and RETURN at once**. A name appears at the bottom right:

![NISHIMOTO](imagenes/nishimoto.png)

![the three keys](imagenes/nishimoto.gif)

It was put there on purpose: it is one more entry in that screen's list of keys, with a routine of its own (`nishimoto`, 0x6B7A). Who Nishimoto is, it does not say. The name is not among the five in the credits.

**Checked** with the keys.

## MOO.NIITANI.COPMPILE

When you save a level to tape, the game first writes a four-letter mark: `LR][`, Lode Runner two. In the cartridge, **right up against that mark**, there is more text (0x685F):

    MOO.NIITANI.COPMPILE

That is Moo Niitani, and Compile with one P too many. **Nobody reads it**: only the first four letters are copied when saving. So it never reaches the screen or the tape.

**Checked:** in everything we ran, the program did not read it once.

## Another key it does not mention

On the level screen, **F** wipes the map you are looking at (`niveles_borrar`, 0x6B72). No caption mentions it. The level in the cartridge is not lost.

## There is no ending

![after level 50](imagenes/despues_del_50.png)

When you clear level 50, the game looks for number 51. It is empty, so **it leaves you on the level screen, at number 1**. No congratulations.

If you have made a 51 with the editor, the game carries on there.

**Checked**, with level 50 marked as cleared in memory.

## The gold that wipes out a rope

A trapped guard drops his gold on the square above **without looking at what is there**. If it was a rope or a ladder, it disappears, and once you take the gold there is only air. This was read in the code (`suelta_el_oro`, 0x5CEA). In its sibling, [*Championship Lode Runner*](https://antxiko.github.io/ChampionshipLodeRunner-disassembly/), we saw it happen.

## Leftovers from an earlier version

Inside there is **another way of ending the game** that nobody calls (0x71F5), with messages that are never seen:

| | |
|---|---|
| TAPE NO READY | |
| RESET WRITE PROTECT | |
| NOT LEVEL | |

The second does not fit an ordinary tape. Perhaps they had some other place to save in mind.

There are also three disabled routines, which return without doing anything. In one you can see how: they put the order to return in front, and what it used to do is still behind it (0x729C).

## The dumps

- **The one on this site** is marked as good in the collections.
- **One with the joystick buttons swapped**: it is two bytes.
- **Another with six different bytes**, scattered among the levels and the drawings.
- **Two disks** with the same program and a loader.
- **A tape from an Italian magazine**, *C16-MSX*, which sold it under the name *Runner*.
- **A Brazilian tape**. We could not compare it: not one piece matches, perhaps because it is packed.

# To do: what could still be better

Version 1.0 is the current version. All three disks ran flawlessly on a real NTSC C64. Nothing here is a crash.

Checked again on 2026-12-30 with the improved `ntsc_check.py` (VICE 3.10, model `ntsc`), next to the original. **Known** means measured or seen, **idea** means untested. Times count from power-on.

| | What | Where | Worth it? |
|---|---|---|---|
| 1 | Music calls that are lost or cut in half | sides 1a and 1b | Yes, if somebody hears it |
| 2 | Black strip at the far left of the scroller | side 1a, scene 12 | Low: no sprite is free |
| 3 | Box ends 2 and 6 lines early for one frame | side 1a, scene 10 | Low, cause unknown |
| 4 | Hexagon plasma about 15% slower | side 1a, scene 9 | Hard |
| 5 | Zoomers and plasmas less tall, some pictures left out | several | Hard: no time left in the frame |
| 6 | Second scene could sit 8 lines lower | side 1a, scene 2 | A matter of taste |
| 7 | Edges of boxes in emulators with full borders | side 1b | Check on real hardware first |

## 1. The music

**Known.**
- Side 1a: at 155, 266, 280 and 350 s one call comes about two frames late, at scene changes. PAL has similar, shorter gaps (1.7 frames) at its scene changes. At 21 s, when side 1a is started by itself, five interrupts for line 250 are set just after that line has begun (`$0457`) and the music stumbles once.
- Side 1b: one short gap at about 180 s, when a box scene waits for the disk.
- Side 1b, scenes 1 to 3: 86 calls from 86M cycles on are interrupted in the middle of a voice. Nobody heard anything wrong on the real C64.
- Fast slides can be slightly off for a moment, because their steps are whole numbers.

**Idea for 21 s.** Set that interrupt a little earlier, or to line 251 or 252. Check first whether it happens at all when the demo is started from disk 0, as it should be.

## 2 and 3. Small faults in the picture

- **Scroller (scene 12):** 7 to 8 pixels at the far left stay black. NTSC shows more there than PAL, and all sprites are in use.
- **Box after the first portrait (scene 10):** for one frame 2 lines shorter at the top and 6 at the bottom. All registers have their normal values, so look at what the memory holds in that frame.

## 4 and 5. Not enough time

PAL uses up to 97% of a frame in these scenes. The versions here are already rebuilt; `NOTES.md` has the timing of each scene. Any gain needs a faster inner loop, not another delay.

## 6. The second scene

The zoomer with the hand could move 8 lines down, as scene 1 did. Line loop, sprites, tables for the center and time limits would all have to move with it.

## 7. Edges

- Side 1b, scenes 5 and 6: while the box moves, an emulator shows 8 columns at the far left in the neighbor's color, and up to 3 pixels at the far right. By the documented picture limits a real C64 hides the left ones.
- Side 1b, big star: its topmost row leaves up to 20 lines early, in lines a real C64 doesn't show.

## Other gaps

- The picture editor on disk 0 is unchanged and was never tested on NTSC.
- Not tried on an Ultimate 64.
- **The oldest NTSC machines** (6567R56A, 64 cycles per line) aren't supported.
- **`patch.bat`** in the release package has never been tried on Windows.

## Before a new version goes out

Compare with PAL again on both NTSC models (`ntsc` and `newntsc`), run the whole chain from disk 0 through both FLIP DISK screens, and try it on a real C64. The original stays untouched; its SHA-1 is in the README of the release. Then update the change log and take the item off this list.

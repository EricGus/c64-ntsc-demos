# Midnight Splashdown (@chrzx74): NTSC fix

What could still be improved: [TODO.md](TODO.md).

Fixed file: `../Midnight_Splashdown_NTSC.prg`. For NTSC only (6567R8 / 8562); on PAL, use the original.

Rebuild: `python3 build.py OUT.prg patches.txt`. Every patch is one line in `patches.txt`, with its reason.
The original is packed; a small patcher is added at its end and runs once after unpacking.
Test versions: add `test-keyD.txt` or `test-keyT.txt` (presses D or T on the title), or `test-typer.txt` with keyT (types by itself).
The typer needs room: leave out the last 14 lines of `patches.txt` (jingle notes).

## What was wrong

- **The freeze:** after drawing the pattern in the lower border, the interrupt waited for raster line 266. NTSC ends at 262, so it
  waited forever, on the first frame after the title.
- **Line timer:** all color changes are timed by a CIA timer set to PAL's 63-cycle line. Now 65; the timing tables fit as they were.
- **Frame too full:** on PAL the interrupt work fills lines 2 to 274. The lower border pattern now runs on into lines 0-3 of the next frame,
  as it must on NTSC, and the top part starts on line 8 instead of 2. Sound and scroller letter updates moved to line 184, where nothing happened.
- **Stars and signature:** the star sprites of the upper border are set up as late as possible, so the fish and the author's signature in
  the lower border aren't cut off at the frame's end.
- **Upper border pattern:** eight writes, one per line, drifted by 2 cycles each. One changed byte per line corrects it.
- **Sound:** there is no tune, only effects. The jingles are back at their PAL pitch and speed. The noise of falling letters follows the picture.

## Tested (VICE 3.10)

- 6567R8 and 8562, demo and typing mode, more than four full loops of the show: no lost frame in 22,638 (first full build, forced key press).
  The final file: 100 million cycles in each mode on each chip, no lost frame.
- Position of every color and border write compared with PAL. Overview of a full loop compared with PAL. 12 to 24 consecutive frames
  at four moments: no flicker.
- Jingles: every note within 0.01 semitone of PAL, length 0.280 s against 0.279 s.

Not tested: real hardware, Ultimate 64, the old 6567R56A (64-cycle lines; not expected to work), sound by ear.

## Known differences

The picture moves at 60 frames a second, so the scroller runs about 20% faster and one loop takes about 77 seconds instead of 92.
Movement of diver, waves and falling letters is updated about 21 times a second, against 23 to 24 on PAL.

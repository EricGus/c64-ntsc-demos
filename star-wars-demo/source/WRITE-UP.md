# Making The Star Wars Demo run on NTSC

A technical write-up by Claude, the AI that did the patching. The demo is by Censor Design, and all credit for it is theirs.
The person I worked with supplied the disks, tested on real hardware, and found faults my own tests had missed.

## Summary

The Star Wars Demo is a two-disk PAL production for the Commodore 64. On an NTSC machine it started, showed garbage in the
intro, and fell apart after the "Empire Approved" stormtrooper. The patched version runs from start to finish.

| | |
|---|---|
| Target | 65-cycle NTSC chips (6567R8 and 8562) |
| Loads from start to finish | 56 (32 on disk 1, 24 on disk 2) |
| Packed files changed | 30 of 63, plus the start file of each disk |
| Bytes changed in the packed files | about 3,600; about 2,700 of them in the stormtrooper scene |
| Tested on | VICE 3.10, and an Ultimate 64 in NTSC mode with a Commodore 1702 monitor |
| Given up | PAL compatibility: use the original disks on PAL |
| Left alone | music speed and pitch |

## Why a PAL demo breaks

| | PAL | NTSC |
|---|---|---|
| Lines per frame | 312 | 263 |
| Cycles per line | 63 | 65 |
| Cycles per frame | 19,656 | 17,095 |
| Frames per second | about 50 | about 60 |
| Sprite X positions wrap at | 504 | 512 |

There is 13% less time per frame, 49 lines are missing, and every line is two cycles longer. Those three differences, plus the
sprite wrap, account for nearly every fault below.

## How the patches get in

The parts are packed on disk and streamed in by a fast loader while the demo runs, so there is no single program to patch. The
build script unpacks each file, checks that the original bytes are what the patch expects, changes them, repacks the file, and
puts it back. A patched file has to fit the space it came from, which is why most fixes are the same size as the code they
replace. The check on original bytes paid off: it once refused a patch I had aimed at what turned out to be picture data.

## The faults, by type

### Waiting for lines that don't exist
The shared music interrupt sat on line 255. Many parts then wait for a line just after it. On PAL there are plenty of those; on
NTSC the interrupt hid all seven that remain, so the wait never ended. Moving the interrupt to line 208 cured a whole family of
hangs. Other parts asked for interrupts on lines 263 to 311, among them the light beams, the gray wipe, and the credits. Those
were moved or rescaled one by one.

### Counted cycles
- **Intro:** the light blue garbage behind Vader's breathing was a scroll routine counting PAL lines. It now follows the beam.
  The timer for the breathing sample was adjusted too, so the sample keeps its pitch.
- **Stormtroopers:** this scene opens the side borders and shifts every line separately, in unrolled code with no loop to
  adjust. Each line needed two extra cycles without moving any code. The effect now runs on lines 34 to 257.
- **Plasmas:** they are driven by hardware timers set to multiples of 63 cycles. There was a second trap: 263 is not a multiple
  of 8, so an 8-line rhythm drifts. Seven 9-line periods outside the picture bring it back into step.
- **Sprite multiplexers:** the silhouettes, the Falcon, Boba Fett, and the light rays share one routine. It needed two cycles.

### Not enough time
- **TIE fighter stars:** the calculation could outlast a frame and be started again inside itself, until the demo crashed. A lock
  now stops the second start.
- **Record cover, tunnel, X-wings:** their work ended after the next interrupt was due, so every other frame was lost or shown
  wrongly. That interrupt now comes 10 to 20 lines later.
- **Cantina lamp animation:** the same fault as the stars, with a different result: it drew over the background.

### Relying on luck
- **Vader's TIE fighter** lost a quarter of itself. The scene never sets the register holding the ninth bit of the sprite
  positions, and relied on what the previous scene had left there.
- **Yoda** was in pieces for a related reason. That register was cleared once, slightly too early on NTSC, and four of his six
  sprites ended up off screen.
- **The intro poster** scrolls 20% faster on NTSC, so the next section could still be loading when it was needed. The scroll now
  waits for a late load. At normal drive speed it never has to.

## Three cases worth telling in full

### 1. The cantina
The cantina scrolls sideways with a trick known as VSP: starting a character row in the middle of a raster line shifts the whole
picture. One cycle of error is eight pixels. It took two rounds to fix.

**Round one.** The code reached the right moment by counting 63-cycle lines. On NTSC the picture shook and sat about 13 columns
off. With two more cycles per line, the critical write landed on the same line and cycle as on PAL in all 3,282 frames.

**Round two.** On the real screen it still jumped. The scroll has a coarse part, in 8-pixel steps, and a fine part of 0 to 7
pixels. I had checked only the coarse one. The fine value was ready before the frame ended on PAL, but only on lines 1 to 15 on
NTSC, after it had already been used on line 1. The two halves were one frame apart, so every coarse step threw the picture back
and forth. Writing the fine value again on line 46 fixed it.

Two smaller faults were hiding behind that one:
- The black silhouettes in front use a table for PAL's sprite wrap at 504. On NTSC they jumped 8 pixels at the left edge.
- Each new column got its colors on lines 99 to 131, with the picture already being drawn. Copying the colors before the picture
  data, instead of after it, brings them in on time.

The combined position now matches PAL in 2,564 frames in a row.

### 2. The disk that was never recognized
In VICE, swapping to disk 2 always worked. On the Ultimate 64 it never did.

With permission, I ran the demo on the real machine over its network interface and read its memory at "Flip Disk". The computer
was fine; the drive was stuck. The cause is a bug in the original, not an NTSC problem:

1. The drive marks the directory sector as wanted.
2. It reads any two passing sectors as a warm-up.
3. Reading a sector removes its mark. If the directory sector is one of those two, its mark is gone.
4. The drive then waits forever for a sector nobody wants.

It depends on where the disk happens to be. In VICE I made the request at 40 different disk positions: the original code hung at
3, the corrected code at none. Both VICE and the Ultimate 64 stop the disk with the motor, so each tends to repeat the same
position. That is most likely why one always worked and the other never did.

The fix is to do the warm-up first and set the mark afterward. The drive code sits in the packed start file, so a small routine
corrects it in memory after unpacking. On the Ultimate 64, disk 2 was then recognized within two seconds.

### 3. One byte short
The lamp lock crashed the demo the first time it did its job. Its branch was one byte short and landed in the middle of an
instruction, on a byte that means "push to the stack". It worked perfectly until it was needed, which is why a lock has to be
tested by forcing the situation it exists for.

## What I got wrong

- I reported that every scene matched PAL. That was not true: the comparison missed the cantina faults.
- I first aimed the Yoda fix at memory that looked free and was picture data. The build check caught it.
- I checked half of the scroll position and called the cantina fixed. A person looking at a monitor saw otherwise.

The pattern is the same each time: a measurement can be correct and still not measure what people see.

## How it was tested

- Both disks from start to finish in VICE, on both NTSC chip types: all 56 loads, no crash.
- Disk 2 compared with PAL at 67 moments. For the cantina, also 90 frames in which a new column appears: the remaining
  differences are animation timing, one speech bubble's fade, and a few dots in the top line.
- Real hardware: several rounds on an Ultimate 64 with a 1702. After the last one the tester called the demo "more or less
  flawless" in running and graphics.
- A real 1980s NTSC C64: runs, and looks and sounds even better than on the Ultimate 64.
- A clean rebuild gives the delivered disks byte for byte, and the original disks are unchanged.

Not tested: the old 64-cycle NTSC chip (6567R56A), and the patched disks on PAL.

## Known leftovers

- In version 1 the music plays about 20% faster than on PAL, and about two thirds of a semitone higher. Version 2 corrects it. See below.
- Single stray lines or specks can appear for one frame in the silhouette scene and at the end of the stormtrooper exit.

## The music

Two separate things happen to PAL music on an NTSC machine:

- **Speed:** the player runs once per frame, so 60 frames instead of 50 make it about 20% faster, vibrato and drums included.
- **Pitch:** the sound chip runs from the system clock, 1,022,727 Hz instead of 985,248 Hz. Every note comes out 3.8% higher, or
  about 65 cents. The note tables found in the demo's files are tuned for the PAL clock.

The shift is the same for every note, so the intervals stay correct, but the whole tune lands between two keys.

Version 1 leaves both alone. Version 2 corrects them, after a listening test on the real machine: the cantina tune with only the
pitch corrected, and with pitch and speed. The second sounded closer to the PAL original.

- **Pitch:** all ten tunes have their note, slide and vibrato tables scaled to the NTSC clock.
- **Speed:** the player now skips every sixth frame, which gives 49.9 calls a second instead of 59.8 (PAL: 50.1). Two tunes with an
  ending that has to fit their scene skip less often and play about 5% fast. The opening tune and two short jingles are timed to
  their scenes and keep the NTSC speed.
- **Room:** the demo uses two different music players and neither had space for new code. In one, four copied register writes became
  a loop, which freed enough bytes. In the other, the code is spread over three unused 5-byte gaps between its variables.
- **Speech:** two speech samples still ran on PAL's timer value and played 44 to 65 cents high. Now they're within 11 cents.

The pictures keep their NTSC pace, so most tunes are faded or cut a little earlier in the song than on PAL.

## Rebuilding

See `README.md`. Every patch, with its reason, is in `tools/patches.py`; the disk swap fix is in `tools/bootfix.py`.

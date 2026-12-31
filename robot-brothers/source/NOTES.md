# Robot Brothers: NTSC notes

What could still be improved: [TODO.md](TODO.md).

Unofficial fix, made with an AI (Claude). One file for both machines: at the start it reads the last raster line, and on PAL it changes nothing.

Original: `robot-brothers.prg`, SHA-1 `b46749f67a11a629afbd1c4881ac553bebe97c93`. Build: `python3 build.py ORIGINAL OUT` (needs acme and `unpacked.bin`, a 64K dump taken at $400C on the original).

## What was wrong on NTSC
- Garbled faces while they talk: a redraw has two frames. During speech it needs up to 34,000 cycles; NTSC has 34,190, less the interrupts. The interrupt changed the head position ($3A) in the middle of drawing. The original counts this in $3D: PAL 0, NTSC 49 in two minutes.
- Speech: 156 samples decoded per frame, about 136 played, so samples were overwritten and phrases cut short. The timer (126 cycles, two PAL lines) drifted across the screen's memory fetches.
- Music and movement 20% fast, music 65 cents sharp.

## The fix (`fix.asm`, patch list in `build.py`)
- One frame in six is "extra": music, movement and scroller wait. If a face isn't finished at the picture change, the extra frame is taken then (credit counter, may go negative).
- Sample timer 130 cycles, plus one interval of a single line per frame, because 263 is odd: exactly 132 samples a frame, always on the lines without a badline. 66 bytes decoded per frame, phrases 108/63/57 frames, 88 bytes in advance.
- Sprites are set before speech and music, not after. The demo swaps that call's target for the forehead scene ($3F53): redirected.
- Note table times 0.9634 (82 notes, $1511/$1563).
- Patches are applied by code at $0400, called where the depacker used to jump to $4008.

## Traps met
- $4000-$4007 is the empty character of one face: code there drew dashes over the black areas.
- The timer's latch must be restored after about cycle 18 of line 242, or the correction is lost in some frames. Only the sample count showed it.
- The scanner's "loses frames" hints are false here: it watches a music write that the demo skips during speech.

# Connection (connection-8580.prg): NTSC fix

What could still be improved: [TODO.md](TODO.md).

Unofficial NTSC version of a one-screen C64 demo: three riders on a rainbow, clouds, stars and music. The patching was done by an AI, Claude, with a human choosing the program and testing. The authors of the original weren't involved, and all credit for the demo goes to them.

**Status:** tested in VICE 3.10 (6567R8 and 8562) and, for version 2, on a real vintage NTSC C64 ("100% as best as I can tell", says the human tester). Not yet tried on an Ultimate 64. The music sounds fine to the human tester (version 1; version 2 plays the same notes).

| File | SHA-1 |
|---|---|
| `connection-8580.prg` (original) | `fa60778d413566174b6a5d94ea528ede17e60bb6` |
| `connection-8580_NTSC_v2.prg` (current) | `24cb96bb5233a7e6bdfe92a2f3b9b5121f05b9b1` |
| `connection-8580_NTSC.prg` (version 1, sources in `v1/`) | `b84d9cb49cc9f0b628901bb68774d0fe869ab0ee` |

## What was wrong

The program uses two clocks. A chain of five raster interrupts draws the picture. A timer interrupt (NMI) at the top of the frame draws the stars in the upper border and plays the music. The timer is set to one PAL frame, 19656 cycles. An NTSC frame has 17095, so there the timer interrupt lands somewhere else in every frame and gets in the way of the picture: riders disappear, the sky has the wrong color in bands, garbage shows below the clouds. The program doesn't stop.

The music is tuned for the PAL clock, so it sounds 65 cents sharp.

## What was changed

1. **Timer:** 17095 cycles, one NTSC frame.
2. **Music moved** from the timer interrupt to the end of the raster interrupt at line 194. NTSC has 49 lines less, and at the top of the frame there was no longer time for music, stars and the cloud scroll.
3. **Music speed:** every sixth call is skipped: 49.86 calls a second (PAL 50.12).
4. **Music pitch:** the player's 96 notes multiplied by 0.9634, rounded.
5. **Drums:** some drum hits use notes past the end of the table and so get the *low* bytes of notes 0, 2, 4 and 5 as pitch. Those four are set by hand.
6. **Riders and wheels:** 5 frames per animation step instead of 4, so 12.0 steps a second (PAL 12.5).
7. **Stars in the upper border:** moved down a little, into the lines an NTSC screen shows.
8. **Cloud scroll:** it no longer writes the invisible row 25, where the sprite pointers are. On NTSC it overlapped the next frame and gave one of the top stars a random picture: three flickering bars near the start (version 1 had this fault).

The code is added behind the packed program (224 bytes) and runs once, after unpacking. On a PAL machine it changes nothing.

## Known differences from PAL

- Clouds and the moving stars run about 20% faster, because they move once per frame.
- The pulse-width sweeps are about 4% smaller, because the player reads their speed from the note table. Median difference 5 of 4096 steps.
- One drum hit (16 Hz) stays 65 cents sharp: it shares a byte with another one.
- The oldest NTSC chip (6567R56A, 262 lines of 64 cycles) isn't supported.

## Tests

- 370 million cycles (six minutes, 21,196 frames) on each NTSC model: every picture split on its line in every frame, no frame missed, stack never deeper. The tightest spot is the cloud scroll, which is done by line 54 and must be done before 56.
- Consecutive frames compared by eye with PAL: no flicker or torn rows. Version 2: also 48 consecutive frames from the first one on, and a trace that shows no stray write to the sprite pointers.
- Music played offline, 9,200 calls: within 6 cents of PAL except 22 values.
- `ntsc_check.py`: no problems found in 180 seconds.
- On PAL, the unpacked program is identical to the original.

## Building

Needs Python 3 and the ACME assembler:

    python3 build.py connection-8580.prg connection-8580_NTSC_v2.prg

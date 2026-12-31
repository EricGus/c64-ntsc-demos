# Edge of Disgrace (Booze Design, 2008): NTSC notes

What could still be improved: [TODO.md](TODO.md).

Status 2026-12-28: all three disks converted. Disk 0, the real start: `../EdgeOfDisgrace_0_NTSC_test2.d64`; side 1a: `../EdgeOfDisgrace_1a_NTSC_test15.d64` (14 can crash at the star on a real C64); both confirmed on a real C64. Side 1b: `../EdgeOfDisgrace_1b_NTSC_test8.d64`, all 9 scenes; all confirmed on a real C64. The picture editor on disk 0 stays as it is (user's wish). Released as v1.0.

Unofficial fix, made with an AI (Claude). The demo is by Booze Design. NTSC only: use the original on PAL.

**Released as version 1.0 on 2026-12-28** (`release.json`, `WRITE-UP.md`; package in `../NTSC-fix-releases/`). To rebuild, copy the `.py`, `.asm`, `.bin`, `.json`, `.inc` and `.tab` files into an empty folder, compile the packer there, and run the three build scripts.

## Build

    cc -O2 -o packer pack.c
    python3 build.py ORIGINAL-1a.d64 OUT.d64

Needs acme and python3. `eod.py DISK...` lists all parts of a disk with their addresses. The warnings about overlapping segments are expected.

- `mkboot.py`: boot file, unpacked, with the NTSC loader. `eod.py`: file table (18/6) and unpacker. `pack.c`, `repack.py`: packer for the demo's own format; it packs 1-6% tighter than the original, so patched parts fit in their old sectors. `scene1.asm`: part 02. `scene2.asm`: part 03, with some routines behind part 04 ($8F80-$8FFF). `test1-src/`: the versions used for test disk 1; `test2-src/`: scene2.asm of test disk 2. `boxchk.py`: counts misplaced border writes in a trace of the labels m1-m8. Run it after every change to part 03. `sim.py`: model of the loader handshake.

## What was found

Originals (from EdgeOfDisgrace.zip, sha1 ef152799682fb0fb86e7241de0a7301fdff52c39): disk 0 `71f0e6b0c9642e922c89bee68f9e6a3eb12a3437`, 1a `3e94e4f72c96cc8fbe2ba33aec849ce11693067f`, 1b `f191d7fe7bc8aaf0b06a028a001edeb88aec900f`.

- Disk 0: the first program is the start of the demo. It installs the loader ($0A00 copied to $0200), asks for side 1a, sends the drive command $B1 to wait for the change, loads part 00, runs the opening at $E900, which loads parts 01-04 meanwhile, and enters the script at $0443 (behind side 1a's own start). Side 1a needs no change for it.
- Disk 0, build: `python3 build0.py ORIGINAL-0.d64 OUT.d64` (`disk0.asm`). Checks in `checks/disk0/`: `sw.py` (run with a disk change), `fr.py` (pictures by frame), `ord.py` (interrupt list ready in time), `mus.py` (music against PAL). Take pictures at $ED0C, not in the lower border: otherwise two frames meet in one picture.
- Disk 0, note and soundtrack player: `extras.py`, called by `build0.py`. Both are single packed files (stream ends the file, pointer at file offset $20). Soundtrack: 16 tunes, list at $CDF9 (start position low), $CE0A (high), $CE1B/$CE2C (player address), $CE3D (bar color); one note table at $083E for all but tune 9, which is recorded register data ($7000-$8718); 10 slide tables, 1 vibrato table. Checks: `mus7.py`, `cmp7.py`, `off.py` (all tunes offline), `mus5.py` (note), `run1.sh` (start one program of the disk by name; the soundtrack's name begins with a space).
- 1a and 1b: 4-block boot file, own fast loader and unpacker at $0200-$0417, everything else in sectors the directory doesn't list. Both sides nearly full.
- Side 1a makes at least 54 loader calls and runs more than 7 minutes on PAL. Side 1b not timed.
- Fault 1, loader: the byte transfer at $03C7 is counted for the PAL clock. The first block arrives corrupted and the computer jams at $FF81, about 10 s in. Black screen.
- Test patch `loader-test.asm`: transfer routine moved to $0120 with longer steps. Delay 0 and 1 fail, 2 and 4 work. PAL still loads as before. $0120 is only a test place: the stack can reach it.
- Fault 2, first effect: interrupts pile up on NTSC (stack pointer falls from $E7 to $9F and on), then it crashes, at about 16 s.
- Seen by the checker on PAL in the first 4 minutes: interrupts on lines 298, 304 and 308; about 15 different 63-cycle line loops ($D011/$D018, up to 199 lines); a one-line timer at $1441; music tuned for PAL.
- $02A6 is not a machine check: it lies inside the loader's own code.
- Loader, final: the drive's code sends a bit pair 9 drive cycles after each clock edge, so what counts is the time from the C64's edge to its next read. PAL has 14, 14, 16, 14 cycles, NTSC needs more. Same-size patch at $03C8, $03D3, $03DE, $03EC, $03FC.
- Every part is a separate packed file, so patches go into the parts themselves: unpack, patch, repack. No code is patched at run time.
- Parts of side 1a: 58 (00-39), side 1b: 32 (00-1F). Part 03 of 1b uses another format (302 blocks from 1/16; not looked at).
- Part 00 is the script: load, call, load, call.
- Part 03, packed, is in memory while scene 1 runs: limit $B2A9 (see `LOW` in repack.py). 9 sectors are free on the disk.
- Zero page used by the new code: $84, $88-$95. Music counter for the skipped call: $9F3D, value 5.
- Scene lengths on PAL from $0F06: box to 1.2 s, zoomer to 20.4 s, then part 06 starts at $A000.
- Scene 3, order of the script: load 07, $0A00 (init), $A003 (waits for $A261=FF), $0A03 (plasma on), load 08, load 0A, $0A06 (waits for $2A06=4), $8A00 (part 0A), load 09.
- Scene 3 zero page: $7E, $7F new; no access to them on PAL between 28M and 70M cycles.
- Plasma budget on NTSC: display ends at line 218, the calculation must end before line 47. It ends on line 45 at the latest, so there is hardly any room for more.
- Plasma lines: $D011 write starts at cycle 52 in plain lines, 53 in star lines and in line 50. One cycle later breaks the change between the two kinds.
- `checks/`: `plchk.sh` (every $D011 write of the plasma, faults counted), `late.sh` (calculations that run into the picture), `w6chk.sh` (window), `corner.py`, `box6.py`, `dots.py` (picture checks: frame complete, nothing beside it). They expect the build's folder with n.prg and the .sym files.
- Scene 4, order of the script: $8A00 (box, part 08), load 09, $0A00 (init), $8A03 (waits for $8CF2=7F), $0A03 (plasma on), load 0B, $0A06 (waits for $3B51=1 and $3B4E=3), then $8000 (part 0B, scene 5).
- Scene 4 lines: every line has the vertical scroll of the next one. $D011 is written so that the old value makes a bad-line condition for one cycle at the start of the line, which keeps the display on without a fetch. Starts on NTSC: ASL $D016 50, STA $D018 56, STX $D011 62.
- Its row counter advances 40 characters per line (modulo 1024). R (picture lines) therefore can't be changed freely: the rows below the picture must fall into $BB20-$BBE7, filled with blanks by init2.
- Budget: the calculation ends on line 42 at the latest and must end before 44. $21 must be below $B0 and $20 below $80 before the first line (page crossings).
- `checks/win.sh` and `zpa.py`: zero page use after each script step (list in steps.txt, from a trace of $0418-$07FF); finds pointers written through before the scene set them.
- `scene4c.asm` ($0900-$09FF) is loaded in front of part 07 and is untouched until the box needs it. `checks/`: `s4chk.sh` (all plasma frames), `late4.sh` (calculations), `wide.py` (wide box), `colc.sh` (color writes), `crop.py` (enlarged crops).
- Scene 5, order of the script: $8000 (block on), load 0C, $8003 (copies the picture), load 0D, 0E, $8006 (waits for $848C=2), $BC00 (face), $0A00 (cloth: builds its code), $0A03 (cloth on; waits for $1859=2 and $185A=3), $BC03 (back to bands), load 0F.
- `gen5a.py` writes `scene5a_code.asm` (block line code) from the original part, with one NOP more per path. `scene5a.asm` part 0B, `scene5b.asm` part 0E, `scene5c.asm` part 0D.
- Cloth memory: display code at $0E5A and D1, each with its clearing code; drawing code at $1E9E and $A800 (free during the cloth); tables A000-A7FF hold 256 addresses for each of the four passes. The setup builds all of it.
- Cloth line: 22 CPU cycles plus the forced bad line. $D011 forces it, so the loop stays wherever it starts: the delays H1 and H2 decide the phase. Compare with PAL: $D018 0, $D011 8, $DD00 12.
- Packed part 0E starts at $E9B2 while the face picture is in memory up to $E7FF.
- `checks/`: `clchk.py` (all cloth frames), `cmp5.py` (pixels against PAL), `colw2.py` (color writes), `ch.py`, `ev.py` (order of events).
- NTSC times in cycles: $8000 90.5M, $BC00 98.1M, $0A03 99.1M, $BC03 117.7M.
- Scene 6, order of the script (changed): $BC03, load 0F, $A800, load 10, 11, 12, $A803 (waits for $AD34=3), $BC00, $0A00 (tube; also moves the tunes), load 15, `tune2` (copies tune 14 to $9000 after the change to $C000), $0781 (music time $18C8), $0A06, $0A03 (waits for $19DF=4), $BC03, $B100, load 16, $B103, $0781 ($1A28), $4B00.
- `scene6a.asm` part 0F, `scene6b.asm` part 11, `scene6c.asm` part 10, `scene6d.asm` part 15, `tunes.py` parts 13 and 14 (run it alone for an offline comparison; it needs m01.bin, m13.bin and m14.bin, the unpacked parts). `gen5a.py ORG BASE START OUT` converts the block code of any copy.
- Tube memory: D0 $0FA0, D1 $307E, each with its clearing code; drawing code $1F9C, $280D, $E800-$F581; plasma rows $3CEE. Tunes travel at $2000 and $2810, wait at $B100, $C600 and $E000.
- The current tune is the high byte at $9F33 (in the wrapper at $9F20). Later parts that change it by patching their own `JSR` must use that byte.
- Parts 13 and 14 aren't loaded any more; their sectors are used by others.
- `checks/`: `tubechk.py` (all tube frames), `eqtube.py` (drawing against PAL's code), `sidcmp.py` (music against PAL), `border.py` (torn border lines in pictures), `uev.py` (order of events).
- NTSC times in cycles for scene 6: $A800 119.8M, $BC00 127.2M, $0A00 127.7M, tune changes 130.7M and 147.0M, $BC03 148.2M, $B100 148.7M, $4B00 154.1M.
- Scene 7, order of the script: $4B00, load 17, 18, $0781 variant $078F ($C00F), $4B03 (waits for $4E7D=8), $8000 (outline), $8009 (waits for the last step), $EA00 (scene 8).
- `scene7a.asm` part 16, `scene7b.asm` part 17 (now up to $8BFF). Outline: $8248 is the first line's index and $8267 the last (both written at $8294). `erase` runs into drawing at $85A5; lines as last drawn are kept at $8164. Flags there: due, ready, done; `fresh` behind the interrupt.
- Part 17 is used again after scene 8 ($8003, then $8009): tested, works.
- `checks/`: `s7chk.py` (border writes of the face), `s7o.py` (outline lines and steps), `tl.sh` (order of work per frame; the address of `leave` in it changes with the build), `linechk.py` (stray lines in pictures).
- NTSC times in cycles: $4B03 159.5M, $8000 178.2M, $EA00 180.0M.
- Scene 8, order of the script: $EA00 (opening), load 19, $1400, $EA03 (waits), $1403 (plasma on), $1406 (waits for $2091=FF), $EA06 (dissolve), load 1A, $EA09, $8003, load 1B, $8009, $3400, load 1C, $3403, $0781 (waits for the music), $0800 (scene 9).
- `scene8a.asm` part 18 ($3900-$42FF is copied to $EA00), `scene8b.asm` part 19, `gen8.py` the shifts (`scene8s.inc`, made by the build). Unrolled code $2125-$3F55, colors-only code $F400-$FBA3 (free until part 1B). New code also at $5600, $66D0, $6ED0 (screen rows never shown) and $3F58.
- Plasma states in $208F: 0 empty, 1 new plasma being worked out, 2-3 running, 4 and up wiping. $2091: 8 more for each plasma. Row n's code ends at `b0`/`b6` with an RTS when that row pauses.
- The last row's calculation must end by line 186. It ends by line 175 in nearly all frames.
- `checks/`: `s8t.py` (write cycles; log from `runs.sh`), `s8c.py` (upper colors of every row), `fin8.sh` (line at which the calculation ends), `cross2.py` (page crossings).
- NTSC times in cycles: $EA00 180.0M, $1403 185.1M, $EA06 213.7M, $8003 218.9M, $0800 223.8M.
- **Look at every scene with the full border** (`checks/run-fullborder.sh` with `VB="-VICIIborders 1"`). VICE's normal window (384 pixels) hides about 16 pixels on each side, and a 1702 shows part of them.
- Scene 1: `VS` in scene1.asm moves the picture down, multiples of 8 only. The number of lines is set by the timer value at the end of build.py (65 per line). `frame`, `calc` and `present` are copied to $A1DB by `setup`. Box tables at $8F20 (top) and $8F40 (height) are changed in build.py. `checks/s1chk.py`: timing of scene 1.
- Possible later: scene 2 (zoomer with the hand) also 8 lines lower. Its line loop, sprites, center tables and time limits would all have to move.
- No sector is free on the disk now (parts 13 and 14 are retired, their table entries point to reused sectors).
- Side 1a has about 16 scenes by our count, up to the FLIP DISK picture: 8 "Booze" picture with colors, 9 hexagons with plasma, 10 two gas mask portraits, 11 checkerboard floor, 12 logo and scroller, 13 textures in an odd window, 14 solid shapes, 15 large squares, 16 eye with FLIP DISK. The change to side 1b needs its own test.
- Scene 9, order of the script: $3400 (wipe in; part 1A), load 1C, $3403, $0781 (music), $0800 (plasma, returns when it's over), load 1D, $4000 (wipe out), load 1E, $4003 (waits), $1000 (outline), load 1F, $1003 (waits), $F600.
- `scene9a.asm` part 1A, `scene9c.asm` part 1C, `scene9d.asm` part 1D, `scene9e.asm` part 1E. Plasma memory: display code D1 $0DC1 and D2 $1DA2 (127 bytes per group), calculation $2D83 and $5EBC, main loop $B800 (in part 1A at $3800), tables $BA00-$BFFF, interrupts $AE00, `which` $08FB. The main loop changes operands at $AE68, $AE6A and $AE6F, so these places are fixed.
- $AD80-$ADBF is an empty sprite and must stay zero. The pictures' sprite pointers are at $AFF8.
- After every $D011 write that forces a fetch, the next opcode must end in 2 (`LDX #`): it is the color of three columns.
- Outline: 45 bytes per step at $2000, `AHEAD` steps. State at $130A-$1336, speeds at $60-$9B.
- `checks/`: `s9chk.sh DISK` (all write cycles of scene 9), `wr.py` (register writes of a frame from a log), `fr.sh` (pictures one frame apart), `px.py` (pixels of a picture).
- NTSC times in cycles: $3400 221.3M, $0800 223.7M, $4000 253.4M, $1000 256.3M, outline ends 258.5M, $F603 264.5M.
- Scene 10, order of the script: $F600 (lines, part 1F), load 20, 21, 22, $F603 (waits), $0A00 (part 20, first portrait), load 23, $0A06 (waits for $11B6=FF), $0A03 (second portrait), load 24, 25, $0A06, $0781 (music time $35/$30), $F606 (lines again), $078F (copies $A000-$CFFF to $1800), load 26, $F609 (waits), $0781 ($36/$80), $1800 (scene 11).
- `scene10a.asm` part 1F, `scene10b.asm` part 20, `tunes.py` parts 22 and 24 (tune22, tune24). Part 20 is N=$1C0 longer; display code at $1377, tables at $E600. `!ifndef` values at the top can be changed with `checks/var.py`, which builds and traces variants side by side.
- States in $1074: 1 display on, 2 wipe in, 3 standing, 4 wipe out, 5 off. `due`: steps to do, `cnt`: half rows left of the last step, `kreq`/`kcur`: first row that is displayed. The part has no byte left.
- Display starts at line 45+8K; K is taken over at line 0. `xLATE` is the line after which no half row is begun.
- Tune changes in part 20: music time $30A0 to $E0, $34C0 to $90.
- `checks/`: `bd.sh` with `body.py` (length of every frame's work, nested frames), `runr.sh` (`RPM=29700`: other drive speeds), `pixcmp.py` (pixels against PAL), `s10chk.py` (register writes), `lutchk.py` (color tables in a RAM dump), `boxes.py` (size of the black box).
- NTSC times in cycles: $F600 258.6M, $0A00 264.4M, $0A06 279.0M, $0AAC 281.2M, $F606 296.1M, $F609 300.7M.
- Scene 11, $1800/$1803: `scene11.asm`, `scene11_delays.asm` (made by `gen11.py`), part 25.
- Scene 12, order of the script: $1000, load 2C, $1003, $B300 (lines), load 2D, $0A00, $B303, $0A03, load 2E and 2F, load 30, $0A06, $BE00 (closing band), load 31, $BE03, $0A00 (scene 13, at $06EE), load 32, $8800.
- `scene12a.asm` part 2C, `scene12b.asm` part 2D (`gen12.py`: heights), `scene12c.asm` part 2F (`gen12c.py`: edges), `sync65.asm`: the demo's timer sync for 65 cycles. $4000-$73FF and $C000 up is the scroller's texture, not free memory.
- Tune calls: $9000 and, from music time $42D8 to $4598, $B100. Counter $9F3D is shared.
- `checks/`: `late.py MODEL DISK LIMIT TRIGGER NAME "trace"...` traces from the first time TRIGGER runs; `shots.py` takes pictures at the Nth run of an address. The trigger must be code that runs rarely. `k12.py`, `chk12.py` (all scroller frames; `sp.txt` holds the address after the last picture line and changes with the build).
- NTSC times in cycles: $0674 302.9M, $1000 344.1M, $B300 345.5M, $0A00 348.8M, $BE00 379.6M, scene 13 381.9M.

## Scene 11 since test disk 13b

- `scene11.asm`, then `floor11.py` with `dp11.json` (the timing). `scene11_delays.asm`, `gen11.py` and `model11.py` belong to test disk 13 (`test13-src/`).
- To calculate again: `test13b-work/` (`dp11.py`, `join11.py 51`; the scripts expect the scratch layout with a `q/` folder; `m11b.bin` goes there). `join11.py` overwrites `dp11.json`.
- Checks there: `real11.py` (calculated against traced), `floorcmp.sh` and `whole11.py` (pictures against PAL), `margin.py` (skipped frames), `var11.py` (variants).
- Memory during the floor: $1100-$17FF is ours; empty screen rows used as carriers: $4200, $42E0, $4600, $46E0.
- The SBC at $1DA5 needs the carry set.
- No sector free; `room.py` lists what packing again would give (07, 0C, 35: one each).

## Scenes 13-16 since test disk 14

- Order of the script: $0A00 (part 31), load 32, $8800, load 33, $8803, $0F00, load 34 and 35, $0F03-$0F0F, load 36, $F400 (bars), load 37, $F403, $6600 (three faces), load 38, $0A00 (init), $6603, $0A03 (rotating face), $0A06, $F406 (bars), load 39, $F409, $3000 (eye), $3003, wait for the other side (loader command $B2), $3006, load 00 of side 1b, $3009, $F40C, load 01 and 02, $F40F, music time $6228, $0443.
- `scene13a.asm` 31, `scene13b.asm` 32, `scene14a.asm` 33, `scene15a.asm` 36 (grown to $F8FF, full), `scene15b.asm` 37, `scene16a.asm` 38 with `gen16.py` (recorded music, one more cycle per line), `scene17a.asm` 39. `tunes.tune35`. The change in part 2B is in build.py.
- Skip counter: $9F3D up to scene 14, $8C29 from the tune of part 35 on.
- Part 33: the only free gap is $1551; $1A7D is a buffer. Part 32: $8B42 is a counter inside code.
- Part 38: X is $FF in the display loop. `T0` sets the phase (line 34, cycle 39-41). Display off bit is set all the time, so a border that closes stays closed.
- Quick tests: `checks/mkdev.py` makes a disk that starts at scene 13, `checks/dev.py` puts scene files on it (`parts.txt`). They expect the scratch layout with u31-u39 (unpacked parts) and `q/`.
- `checks/`: `whole.sh` (whole side five ways, one minute), `reg.sh` (pictures against the last disk), `cmpl.py` (write cycles per line, PAL against NTSC), `flip.py` (puts side 1b into the drive). Count every music call over the whole side after each change: a gap of 2 frames is a dropped frame.
- NTSC times in cycles: scene 13 381.7M, solids 419M, bars 501M, faces 503M, rotating face 510.5M, eye 534M, FLIP DISK 537M.
- One sector is free.

## Side 1b

Build: `python3 build1b.py ORIGINAL-1b.d64 OUT.d64` (needs `b1b.bin`, the unpacked loader, and `packer`). Tools in `checks/side1b/`.

Scenes (PAL times, side started alone): 1 video 16-50 s; 2 plasma and bars 55-75; 3 "Booze" picture 80-100; 4 "Edge of Disgrace" woman and robot 105-140; 5 texture zoomer with green balls 150-175; 6 "Booze" zoomer with purple balls 188-219; 7 tilted checkerboard 233-242; 8 dot figures 255-289; 9 stars and closing picture from 310 on, stays.

Places the scanner listed at the start (all handled in test 7): line 299 at $630E; 264-274 at $EB06, $EABD, $EA2D; 304 at $1338, $12ED, $12A2, 297 at $1269; 291/292 at $C56B, $C582; 304 at $3658, $3737. Line timers $0CAC, $6069, $0A31, $0DD3. 63-cycle loops $6483, $667A, $0C01, $0AAC, $A57A, $A383, $115C, $1189.

Scene 1: part 02 $3800-$493F, part 03 raw stream. $3806 frame handler, $385E lines above, $38CD (runs at $20) row handler, $389F below. $3D80 zoom step 127-0. Free: $4400-$447F (used for the pacing).

Scene 2, order of the script: load 04, $3803, $0A00 (opening box), load 05, 06, $1500 (makes the plasma's code), $0A03 (waits for $0C1D=FF), $1503 (plasma on), load 07, $1506 (waits for $3C7B bit 7, then switches the calculation off), $8000 (closing box), load 08, $8003 (waits for $8238=FF), music time $0CA4, $0900 (scene 3).
`b2a.asm` part 04, `b2b.asm` part 05, `b2c.asm` part 07. `plasma.tab`/`plasma.inc` (result table, packing weights) come from `checks/side1b/scene2/`: `pl.py` (memory after the start routine), `pl7.py` (search), `pltab2.py` (proof for all positions), `sim1.py` (built part against the original in the simulator). The last byte of plasma.tab must stay 0 ($3FFF).
Scene 2 memory: line code $1A46-$327D, calculation $331F, sums $3400-$36D1, characters $3700, $3F00 result table; packed steps $A900 (X) and $AF00 (Y). Budget: done by line 42 at the latest, must end before 45.
NTSC times in cycles: $0A00 52.3M, $1503 57.2M, $8000 74.8M, $0900 83.8M. Delays D0-D3 in `build1b.py`.
Scanner "line 286 at $3B49" was a false alarm: STA ($10),Y into the RAM below the registers. The scanner now leaves such writes out.
"Gray dots" on `newntsc` at color writes are the chip (8562), also on PAL's 8565.

Scene 3, order of the script: load 08, $8003, music time $0CA4, $0900 (start), $0903 (waits for $0DF7=$0C), load 09, $F200 (scene 4), load 0A, $F203.
`b3.asm` part 08, `b0.asm` part 00 (music handler before the video). Interrupts: line 0 $09EB, line 49/50 $0A39/$0A59/$0A82, rows $0915, line 248/249 $09A1 (drawing $0FE2, then music). New code at $0D0B and $0D76; the start routine's first and last third at $3B20-$3B6C. $3B80 up: sprites.
NTSC times in cycles: $0900 82.9M, picture 85.2M, $F200 108.1M. Checks: `checks/side1b/scene3/` (`s3.py` frame schedule, `gaps.py` music calls, `crop.py` enlarged strips).

Scanner, seen while using it: it named the loader crash and all missing lines, but not the torn rows. Idea: compare the cycle of each $D011 write around 10-14 between PAL and NTSC on lines where it makes or cancels a badline.
False alarm on 1a test 15: "line 287 at $6862" (rotating face). Its $D011 writes briefly set bit 7 while $D012 still holds $1F; both are set again before it matters. Idea: only report a missing line if the pair stays that way until the line would come.
Full chain disk 0 test 2 -> 1a test 15 -> 1b test 1 on NTSC: reaches scene 2 of side 1b.
VICE: `ignore` takes hex; a checkpoint's screenshot command repeats at every later hit unless it ends with `delete N` (see `inside.sh`).

Scene 4, order of the script: $F200 (box, part 09), load 0A, $F203, load 0C (tune at $E800), load 0D (tune at $9000), then $6000. `b4a.asm` part 09, `b4b.asm` part 0A (uses b4a's labels). Tune changes by music position in $0AE5: $16 to $E800 (waits for $ED2A=$CE, `sw` in b4a), $18/$C0 to $9000 (11 s to spare).
NTSC times in cycles: $F200 108.2M, $E800 130.4M, $9000 144.8M, $6000 150.2M.

Scene 5: part 0E box, part 0F zoomer. `ed5a.py`/`ed5b.py` hold the changes by original address, `mksrc.py` makes `b5a.asm`/`b5b.asm` from the unpacked parts (build1b.py runs it). `b5b.sym` plus `checks/side1b/scene5/st.py` translate original addresses to new ones.

Scene 6: part 10 box (`ed10.py`, `b6a.asm`), part 11 zoomer (`ed11.py`, `b6b.asm`, extra code at $1E10; $1C00-$1CFF is a table, zeros included). Scene 7: part 14 falling box (`ed14.py`, `b7a.asm`), part 16 patterns (`b7c.asm`, a hand-written overlay at $1EB0). Tunes: parts 15 and 19 (hex); the player at $1800 bridges the change and has its own counter. `A=b6b zsh go.sh OUT` builds and shows that part's errors. Script, NTSC cycles: zoomer until 228M, $E900 falling box, $1E00 230M, $1E03 242M, $1000 (scene 8) 249.6M. Box sprites: the swing needs $E8, the resting position $E0. Side 1b runs about 1.8 s behind PAL from its first load on (loading is slower); scenes that wait for a music position must accept a later one. One free sector left on the disk. Checks: `checks/side1b/scene6/` (`nob.py`, `zoomchk.py`, `wk.py`, `pos.sh`), `scene7/outl.py`.

Zoomer memory: $2600,$2700,$2900,$2A00 ring of four prepared tables; $179F column code; $1A00 fill routines, built over the set-up code. Zero page $40-$51, $60-$69, $6A-$85. PAD0 and PAD2 keep interrupt entries and tables in one page (asserts).
NTSC times: zoomer 160.4M-182M, color bars before and after it, $A000 (scene 6) 184.2M. Two sectors are free.
Handy: the music handler at $9DAD runs once a frame from 144.8M on, good for `inside.sh` pictures by frame number.
Test every scene at several drive speeds (`XO='-drive8rpm 30200'`): it changes the moment a scene starts, and found two faults that the plain run did not show.

After test 5: `tail` in b4a.asm decides when the scroller's step 15 (color RAM) runs. `seth` in ed5a.py keeps the box's drawing behind the music. Check each new scene with the skill's `sidcmp.py` (entries e800,9000, lowest PC 9000) and with `cap.sh`/`odd.py` over every frame.
Scenes 1-3 have the same pitch and registers as PAL (5631 calls, only a drum's slide rounds differently), but from 86M cycles on 86 calls are interrupted inside a voice. The user heard nothing wrong there on the real C64; look at it if the music there is ever called rough.

Scene 8: part 17 green box (`ed17.py`, `b8a.asm`), 1A rope and columns (`ed1a.py`, `b8b.asm`), 1C dot figures (`b8c.asm`, a hand-written overlay; `build1b.py` first moves the product tables from pages A1-AC to D0-DB). Script: load 17, 18, 19 (tune); $1E03; $1000; load 1A; $1003; $C000; load 1B, copied to $DC00-$FFFF; load 1C; $C003; $0A00.

- Dot figures: three code sets (calculation and drawing), addresses in `p1`, `p2`, `p3` of b8c.asm; code that doesn't fit in one place is split with a JMP (`split`). `ready` = pictures waiting, `credit` = pictures due. Interrupts by CIA 2 timer A: lines 58, 106, 154, 202 (music), 250 (drawing, ends in the next frame's line 57-66 with 739/735/661 pictures per figure).
- Checks in `checks/side1b/scene8`: `dots.sh` (pictures per frame, where drawing ends), `ramat.sh` (bitmaps at the n-th picture, to compare with PAL), `capat.sh` (screenshots at the n-th run of an address), `wl.py` (register writes per line).

Scene 9: part 1D fade (`b9d.asm`), 1E small stars (`b9e.asm`), 1F big star and closing picture (`b9f.asm`). Script: load 1D; $C000; load 1E; $C003; $AE00; load 1F; $AE03; wait for music $39/$48; $3600; endless loop. The star's list: 9 rows, one interrupt per row, `off` (line 5 or 13) ends the frame and changes lists, main interrupt in line 249. `checks/side1b/scene9/star.py`: gaps and jumps in the star's outline over all pictures.

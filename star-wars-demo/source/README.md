# The Star Wars Demo (Censor Design) - NTSC fix

What could still be improved: [TODO.md](TODO.md).

Patched disks: `../StarWarsDemo_NTSC/starwars_s1_NTSC.d64` and `starwars_s2_NTSC.d64`.
v2 (corrected music, see below): `../StarWarsDemo_NTSC_v2/`. v1, frozen: `../StarWarsDemo_NTSC_v1/` (same as `../StarWarsDemo_NTSC/`).
Target: 65-cycle NTSC (6567R8 / 8562). PAL compatibility was dropped; use the original disks on PAL.

## Rebuild
    cd tools && cc -O2 -o pk pk.c && mkdir -p out && python3 build.py out/w
Writes `out/w1.d64` and `out/w2.d64`, identical to the delivered disks. The build checks the original disks' SHA-1 and every
original byte before patching. `patches.py` holds every patch with its reason.

For v2: `python3 music.py out/v` writes `out/v1.d64` and `out/v2.d64` (disk 1 and disk 2). `music.py` adds the music
changes on top of `patches.py`.

Keep `tools/w/files.pkl` (the list of files on the original disks): the build needs it and can't recreate it.

## What was wrong
- Intro: the scroll was cycle-counted for PAL (light blue garbage), sample timer adjusted to keep the pitch.
- Shared music interrupt on line 255 hid the few lines after 255 that the parts wait for -> hangs. Moved to 208.
- Interrupts on lines 263-311, which NTSC doesn't have (light beams, gray wipe, others).
- Storm troopers: opened side borders and per-line stretching rebuilt for 65 cycles per line.
- TIE fighter stars: calculation restarted inside itself when longer than a frame -> crash. Now locked.
- Sprite multiplexers (silhouettes, Falcon, Boba Fett, light rays): 2 cycles later; "sprites off" step removed.
- Work that ends after line 0 of the next frame: next interrupt moved to line 10-20 (record cover, tunnel, X-wings).
- Trooper exit wipe: six sprite rows instead of seven, X positions $1F8-$1FF no longer skipped.
- Intro pictures (found on a U64): NTSC scrolls 20% faster, so the next part of the poster can still be loading when it is
  needed. The original then showed old memory and lost the next load request, so everything after it was out of place.
  Now requests are counted and the scroll and texts pause until the load is done. At normal drive speed it never pauses.
- Darth Vader's TIE fighter (found on a U64): the part never sets $D010 and relied on the previous part's last value.
- Cantina (found on a U64): it scrolls sideways by starting a badline in the middle of a line (VSP), where one cycle of error
  moves the picture 8 pixels. The code counted 63-cycle lines, so the picture jittered and sat about 13 columns off.
- Yoda in the cantina (found on a U64): $D010 was cleared once, too early on NTSC, and four of his six sprites ended up off
  screen. The lamp animation behind the band could start inside itself and draw over the picture. Now locked.
- Cantina scroll still jumped (reported on the U64 after the VSP fix). Three causes, all on disk 2:
  the fine scroll `$26` is ready at lines 1-15 on NTSC, after `$D016` was written on line 1, so it lagged a frame behind the
  column and the picture jumped 8 pixels at each column change (now written again on line 46);
  the black silhouettes in front used a table for PAL's sprite wrap at 504 and jumped 8 pixels at the left edge (`$5B85`);
  a new column's colors were written with the beam already in the picture (`$5994`: colors now copied before the picture data).
  In VICE the scroll position now equals PAL in every frame (2564 in a row), on both NTSC chips. Afterward the user called running and
  graphics "more or less flawless".
- "Flip disk" never recognized disk 2 (found on a U64; a fault of the original, not of NTSC): the drive code marked the directory
  sector as wanted, then did two warm-up reads of any passing sector. If one was the directory sector, the mark was lost and
  the drive waited forever. A U64 stops its virtual disk with the motor, so it hit the same bad position every time.
  Fixed in the start file of both disks (`bootfix.py`): warm-up first, then the mark.
- Plasmas: CIA timers from 63- to 65-cycle lines. Credits: border and sprite clearing.

## Tested (VICE 3.10, models ntsc and newntsc)
Both disks from start to the last picture, 32 + 24 loads, no hang or crash; lost frames about as on PAL.
Live disk swaps from about 5 to 75 seconds after the "flip disk" screen, with 1541, 1541-II and 1571 drives and drive
speeds from 294 to 306 rpm: all work. Disk 2 also starts by itself (LOAD"*",8,1), as in the original.
Intro with loads made 1 to 5 million cycles late (patches_slowtest.py with build_with.py): picture stays intact.
Disk 2 compared with PAL scene by scene at 67 moments, position and shape. In the cantina all 3282 frames write the
scroll register on the same line and cycle as PAL. (An earlier comparison missed the cantina faults.)
Two tests on a real Ultimate 64 (NTSC, 1702 monitor), 2026-12-23: intro garbage, TIE fault, cantina jitter and broken Yoda (all
fixed since), and disk 2 not recognized at "flip disk". Third run the same day with the corrected drive code, driven over the
network: disk 2 recognized within 2 seconds and the cantina started. In VICE, with the request at 40 disk positions: the old
drive code hangs at 3, the new one at none.
Real 1980s NTSC C64 (2026-12-24): runs, and looks and sounds even better than on the Ultimate 64.
Not tested: the old 64-cycle 6567R56A, PAL with the patched disks.

## Known leftovers
- v1 only: music runs about 20% faster than on PAL and about 65 cents sharp, as usual on NTSC. v2 corrects it.
- Single stray lines or specks for one frame can appear in the silhouette scene and at the bottom edge of the trooper exit.

## v2: the music (2026-12-23)
Everything else is identical to v1. Changed files: 1/0, 1/13, 1/14, 1/23, 1/26, 1/33 and 2/0, 2/1, 2/8, 2/14, 2/25.
- Pitch, all ten tunes: note, slide and vibrato tables scaled by 985248/1022727.
- Speed: the player skips every Nth call. Two different players are used, so there are two versions of the skip code.

| Tune | Skips | Speed vs. PAL | Why |
|---|---|---|---|
| Opening (1/0), two jingles (1/13, 2/1) | none | +19% | short pieces timed to their scene |
| Troopers to Falcon (1/14), briefing (1/26), record cover (1/33), cantina (2/0), credits (2/25) | 1 in 6 | -0.5% | |
| After the cantina (2/8) | 1 in 9 | +6% | has an ending that must fit the scene |
| Plasma to vortex (2/14) | 1 in 8 | +4.5% | same |

- Speech samples in the poster and briefing parts (1/23): 130 instead of 126 cycles per sample. They were 44-65 cents sharp in v1,
  now 11.
- The scenes keep their NTSC pace, so most tunes are cut or faded a little earlier in the song than on PAL.

Checked in VICE: every tune frame by frame against the original player offline (`cmptune.py`), and over the whole demo against
PAL (`sync.py`); all 56 loads with a live disk swap on `ntsc` and `newntsc`, no hang; load times within 0.6 s of v1; screenshots
of 20 moments next to v1. Known differences: very fast slides (a fraction of a second), and a 14-second rising sweep at the start of
2/8 that ends about 50 cents high, because its step is a whole number. Played on a real U64 with a live disk swap on 2026-12-23:
the user called the music "much improved". Only remark: a couple of harsh notes at the start of the end credits (cause not looked into).

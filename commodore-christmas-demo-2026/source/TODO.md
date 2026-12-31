# To do: what could still be better

Version 5 is the current and, for now, last version. It runs from start to finish, on a real NTSC C64 too. Nothing here is a crash. These are the known leftovers, with a starting point for each, for us or for anyone who wants to try.

Measured on 2026-12-30 in VICE 3.10, version 5 (model `ntsc`) next to the original (PAL). Times count from power-on. **Known** means measured; **idea** means untested.

| | What | Where | Worth it? |
|---|---|---|---|
| 1 | Lines flash in the Censor Design logo while it slides in | 35-55 s | Yes, the only real flaw |
| 2 | The same logo moves only in every second frame | 35-55 s | Goes together with 1 |
| 3 | Outlined snowflakes stay twice as long | 249-276 s | Only if it turns out to be easy |
| 4 | Scrolling greetings run at half speed | about 318-348 s | Hard: needs a rewrite |
| 5 | A word in "wishes" may jump for one frame | 372-388 s | Low |
| 6 | Unchecked hint about a sprite picture | 160 s | Look first, may be nothing |

## 1 and 2. The logo slides in

**What you see.** PAL moves the logo in every frame. Version 5 moves it in every second frame, in steps twice as large. In the first of the two frames, single lines are wrong (about 25 lines apart, for example 173 and 198 in the picture), one line higher at each step. PAL never shows them. Picture: `writeup-material/logo-slide-PAL-top-v5-two-frames-below.png`.

**Known.**
- The interrupt at `$96E6` (line 250) ends the picture, calls the music (`$0C03`) and then the work, `$974B`. `$9700` onward is where version 5 jumps to its own code at `$0184` (source: `ntscfix.asm`, search for `BUSY`).
- That code skips the work while the last one is still running (flag in `$F9`). It was meant for the odd late frame, but it triggers in every second one.
- On PAL the work takes 3,400 cycles typically and 5,300 at most, from line 256 on. It is done before the next picture starts.
- NTSC has only about 3,600 cycles between line 256 and the next picture, less what interrupts take. So the typical case nearly fits and the long ones don't. In version 5 the work is interrupted by the whole next picture and ends about 17,700 cycles after it started.

**Probably the cause of the lines** (not proven): the work is still changing the picture data while the picture is being drawn.

**Ideas.**
- Start the work before the music call, or move the music to a calmer place. That alone may be enough for the typical frames.
- Split the work: finish the part that the top of the picture needs first, the rest behind the beam.
- If only the flashing should go: do the work for a step in one go, and show it a frame later.

## 3. The outlined snowflakes

**Known.** 13 seconds on PAL, 27 in version 5. The interrupt at `$0970` runs in every frame on both. The main work, `$09A3` (called at `$0995`, only if the last one is done), runs 208 times on PAL and 254 times on NTSC, so each run takes far longer: about 3 frames on PAL, 6 to 7 on NTSC. The closing part (`$0967`) is the same on both, 9 steps.

**Not known.** Why. 13% fewer cycles per frame can't explain twice the time, so something else must be taking time or making it wait. Look at what runs between two calls, loading from disk included.

## 4. The scrolling greetings

**Known.** No glitches in 60 frames in a row. The fastest rows move about 38 pixels a second, 75 on PAL. That was deliberate: one row step costs about 2,100 cycles, and there is room for about 1.3 per frame instead of 3.0 (comment in `sphere.asm`). The speeds are scaled by 7/16 there.

**Ideas.** A faster row step (unrolled, or tables instead of calculations), or work prepared ahead. Raising the speed alone brings back the overrun.

## 5. "When all your wishes come true"

**Known.** The position table is updated while the beam reads it. Updating the rows in reverse cut the collisions from 107 to 3 in 2,867 reads (`wsync.asm`). A viewer still saw rare one-frame flickers. None showed up in 60 frames in a row.

**Idea.** Update a second table and switch between the two at a safe line.

## 6. A sprite picture that may be written too late

The checker reported it once at 160 s (`$AB3F` writes the sprite pointer `$C3F9`), and not in another run. Nobody has looked at the picture yet.

## How to measure

Tools from the skill `c64-ntsc-fix` (they need VICE; `motion.py` also needs ffmpeg):

```bash
ntsc_check.py FIXED.d64 --pal ORIGINAL.d64 --seconds 420
```
```bash
motion.py ntsc FIXED.d64 96e8 1080 40 --limit 58
```
```bash
motion.py c64 ORIGINAL.d64 96e8 760 40 --limit 40
```

The last two show the logo. Item 1 is solved when `motion.py` no longer lists lines that look different for one frame, item 2 when no strip shows a pattern like `0 ? 0 ?`. PAL shows neither. For the greetings use `ntsc FIXED.d64 e745 855 40 --limit 340` and `c64 ORIGINAL.d64 8002 771 40 --limit 336`. The hit numbers fit version 5; another build may need others.

## Before a new version goes out

Memory and disk space are very tight, and a change in one scene can break another. So: the whole demo on both NTSC models, compared with PAL, and a run on a real C64. The original disk stays untouched (SHA-1 in the README). Add what changed to `CHANGELOG.md`, and take the item off this list.

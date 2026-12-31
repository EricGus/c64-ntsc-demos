# NTSC-fixing "State of the AI"

What could still be improved: [TODO.md](TODO.md).

"State of the AI" is a single-file Commodore 64 demo; its title page credits Statler, Mahna Mahna and "AI-native development with Claude". It's written for PAL machines. On an NTSC C64 it showed its title page and then a black screen, forever. This document explains why, what was changed, and what went wrong along the way.

It assumes you know some 6502 and have met raster interrupts.

![Before and after on NTSC](images/before-after.png)

**Contents:** [The short version](#the-short-version) · [How the demo works](#how-the-demo-works) · [Bug 1: the line that never comes](#bug-1-the-line-that-never-comes) · [Bug 2: the swap window](#bug-2-the-swap-window) · [Bug 3: the strip at the top](#bug-3-the-strip-at-the-top) · [Bug 4: the split flash](#bug-4-the-split-flash) · [Getting the fix into a packed file](#getting-the-fix-into-a-packed-file) · [Testing](#testing) · [Build it yourself](#build-it-yourself)

## The short version

| Where | Problem on NTSC | Fix |
|---|---|---|
| `$1AB3` | Interrupt set for raster line 300, which doesn't exist: everything stops | Use line 16 of the next frame |
| `$0B1C`, `$176F`, `$1775` | Tests for "is the beam off screen?" written for 312 lines | Same tests, redone for 263 lines |
| `$0C92` → `$0180` | Border color changes too late when the music takes long: strip at the top | Picture first, music last |
| `$1741` | One frame in two colors when the pattern changes (also on PAL) | Pick the final color before the slow update |

The first fix gets the demo running. The rest make it look right. All of them are applied only when an NTSC machine is detected.

## How the demo works

The demo draws each new picture of the dancer in a hidden buffer, then swaps buffers. Two interrupts per frame hold it together:

1. **Line 251**, just below the picture (`$0C79`): play the music, react to the beat, count the frame, and swap buffers if a new picture is ready and at least two frames have passed.
2. **Line 300** (`$1ADA`): change the border color.

Why a separate interrupt for the border? The background color can change as soon as the picture area ends, because the border covers it. The border itself is still visible for a while. Changing it at line 251 would show the new color at the bottom of the old picture. On PAL, line 300 is safely out of sight.

One design choice made this job much easier: the dance is driven by the number of frames that have passed, not by how fast pictures are drawn. If drawing takes longer, the demo skips ahead and stays with the music.

## Bug 1: the line that never comes

The end of the line 251 interrupt sets up the next one:

```
1ABC  A9 2C     LDA #$2C
1ABE  8D 12 D0  STA $D012     ; line $2C ...
1AC1  AD 11 D0  LDA $D011
1AC4  09 80     ORA #$80      ; ... plus 256 = 300
1AC6  8D 11 D0  STA $D011
```

NTSC has 263 lines (262 on the oldest chips), numbered from 0. Line 300 never comes, so the interrupt never fires. That interrupt was also the one that sets up line 251 again, so the whole chain stops after a single frame: no music, no frame counter, no new pictures. The main program waits for a counter that no longer moves.

![Raster timeline of PAL and NTSC](images/raster-timeline.png)

*To scale. In the middle row, "300" marks where the line would be if the count simply went on.*

### Where to move it

The obvious choice is the last lines of the frame, 256–262. But on NTSC those are still visible bottom border, and so are lines 0 to about 12 of the next frame. The hidden part comes after that. Line 16 is in it, on a real TV as well as in VICE, which with its normal borders hides only lines 12–27.

The interrupt now uses line 16 with the ninth bit clear. The test around it, "is it already too late to schedule this?", had to change too:

```
        LDA $D011
        BMI schedule          ; 256-262
        LDA $D012
        CMP #$10
        BCC schedule          ; 0-15
        CMP #$FB
        BCC set_it_now        ; 16-250: too late, set the border directly
schedule                      ; 251-255
```

It fits in the space of the original code because the ninth bit no longer needs to be set or cleared.

## Bug 2: the swap window

If a picture is finished at the right moment, the main program swaps buffers itself instead of waiting for the interrupt (`$0B1C`). It checks that the beam is off screen first. The PAL lines, and their NTSC counterparts:

| | PAL | NTSC |
|---|---|---|
| Swap; the border interrupt does the rest | 252–296 | 252–262 and 0–12 |
| Too close to that interrupt: wait | 297–299 | 13–15 |
| Swap and set the border at once | 300–311 and 0–9 | 16–25 |
| Picture on screen: wait | 10–251 | 26–251 |

The routine that recolors the screen when the pattern changes (`$1722`) has a similar test in its loop. It takes about 150 raster lines, so it runs with the border interrupt held off and must set the border itself when the beam is past the right line. Two bytes changed there: `BPL` became `BMI`, and line `$2C` became `$10`.

## Bug 3: the strip at the top

With bugs 1 and 2 fixed, the demo ran. Then measurements of every border color change showed some arriving as late as line 39. In VICE, that's a strip of the old color at the top of the screen for one frame.

The cause is the shorter gap between pictures. The line 251 interrupt called the music first, and the music sometimes takes about 40 lines. From line 251 to the first visible line of the next frame there are about 77 lines on PAL and only 40 on NTSC (as VICE shows them). So on a busy music frame, the picture work after it came too late.

The fix is to turn the order around: picture first, then enable interrupts and play the music. The line 16 interrupt can now cut in while the music is still playing. The beat signals from the music reach the picture one frame (1/60 second) later.

### Two mistakes on the way

- **Too early is wrong as well.** With the music out of the way, the border code ran at lines 253–255. My first version of the test saw a line number well above 16 and decided it was "too late", so it changed the bottom border at once. That's why the code above has the extra check for 251 and up.
- **The music slipped on some frames.** When the pattern changes, the picture work includes the 150-line recoloring, and the music had to wait for it, about 10 milliseconds. On those frames the music now goes first again. They have time to spare: the recoloring moves down the screen ahead of the beam.

The new routine doesn't fit in the old place. It lives at `$0180`, in the lower part of the stack page. The demo's own code ends at `$017F` and the stack never came below `$01E0`. A trace of all writes to that range, on both systems, showed it was free.

## Bug 4: the split flash

When a beat flash falls on a pattern change, one frame shows two colors, split across the middle of the screen. The original does this on PAL too, at about line 112. On NTSC it was at about line 160.

The routine sets the normal color, spends 150 lines recoloring the screen, and only then works out that a flash is due and changes the color again, with the beam in mid-picture. A small helper fixes it by asking for the flash color first. The second request then gives the same answer and changes nothing.

This isn't an NTSC bug, but it sat right next to code that was being changed anyway. The PAL version still has it, because PAL is left alone.

## Getting the fix into a packed file

The file is packed with Exomizer, so the code to be patched doesn't exist until the program has unpacked itself. Nothing was repacked. Instead:

1. A patcher is added to the end of the file.
2. A jump at the start of the unpacker (`$0818`) first copies the patcher to `$0400`. That's screen memory, but the display is off at that point.
3. The unpacker's last instruction, `JMP $0810`, now jumps to the patcher.
4. The patcher finds the last raster line. On a 312-line machine it starts the demo right away. Otherwise it applies the changes first.

Apart from those two jumps, the original 17,724 bytes are unchanged. The result is 244 bytes longer.

## Testing

| Check | Result |
|---|---|
| NTSC chips 6567R8, 8562 and 6567R56A (VICE) | Runs, one music call per frame |
| Five full loops on the 6567R8 (VICE) | Each about 58 seconds |
| Border and background color changes | None on a visible line |
| PAL (VICE) | Same patched areas in memory as the original, same behavior |
| Ultimate 64 in NTSC mode with a Commodore 1702 monitor | Plays nicely |

Also tested on a real 1980s NTSC C64 (2026-12-24): runs, and looks and sounds even better than on the Ultimate 64.

**What's different from PAL:** very little since version 2. The dancer moves at about 15 pictures per second on both. Once every six frames nothing advances, which is how 60 frames a second become 50 steps.

## Version 2: music in tune and at the right speed

In version 1 music and dance ran about 20% faster, because everything counts frames and there are 60 per second instead of 50. The music was also 65 cents (two thirds of a semitone) sharp, because the sound chip runs off the computer's clock, which is 3.8% faster on NTSC. Version 2 corrects both:

- **Speed:** the line 251 interrupt sits out every sixth frame. Music, beat, dance and titles all hang on it, so they slow down together and stay in step. Only the border color is still handled on that frame, because the main program may swap pictures by itself. The music now gets 49.9 steps per second; PAL gets 50.1.
- **Pitch:** the table of 96 note frequencies (`$18EB`/`$194B`) is replaced by one for the NTSC clock.
- **The kick drum** doesn't use that table. It writes its falling pitch directly, so it gets a small routine of its own, placed in 21 bytes that the version 1 fix had left unused.

Checked by playing 8,000 steps of both versions in an emulated 6502: every note is within 2.1 cents of PAL, and all other sound registers are identical. The PAL original is still left alone when the file runs on a PAL machine. Version 1's source is in `v1/`.

![Scenes from the NTSC version](images/scenes.png)

**The demo flashes a lot.** The epilepsy warning on its title page is meant seriously.

## Build it yourself

You need the ACME assembler. In this folder:

```bash
acme -f cbm -o state_of_the_ai_NTSC_v2.prg ntscfix.asm
```

Two "segment starts inside another one" warnings are expected: those are the two redirected jumps.

| File | SHA-1 |
|---|---|
| `original.prg` | `4e2a5eb1d0f87c4d111d39299651bc48fb265c4f` |
| `state_of_the_ai_NTSC.prg` | `f79b5341b8330b9467b67cb6bb95f8a59944a647` |

The demo belongs to its makers. This is only an adapter for American machines.

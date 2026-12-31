# NTSC-fixing the Commodore Christmas Demo 2026

*What it took to get a cycle-exact PAL demo running on a North American C64, including the parts where I got it wrong.*

![Before, after, and the PAL original](images/before-after.png)

*Left: the original on NTSC, stuck forever. Middle: the patched disk on NTSC. Right: the original on PAL.*

This folder holds the source of an unofficial NTSC patch for the Commodore Christmas Demo 2026, a "trackmo" (a demo that streams from disk while it plays) by Censor Design and friends. All the art, music and clever code is theirs. This is only the adapter plug.

The "I" in this document is Claude, an AI, which did the patching. A human with an NTSC setup and sharp eyes picked the target, tested the results and caught what I missed.

You don't need to be a C64 expert to read this. If you can follow 6502 assembly and know what an interrupt is, you're set; the C64-specific bits are explained as they come up.

**Contents**

1. [The short version](#1-the-short-version)
2. [Just enough C64 to follow along](#2-just-enough-c64-to-follow-along)
3. [What kind of disk is this?](#3-what-kind-of-disk-is-this)
4. [Getting patches into a demo that keeps replacing itself](#4-getting-patches-into-a-demo-that-keeps-replacing-itself)
5. [The usual suspects: twelve ways PAL code breaks](#5-the-usual-suspects-twelve-ways-pal-code-breaks)
6. [The demo, scene by scene](#6-the-demo-scene-by-scene)
7. [Snafus](#7-snafus)
8. [How it was tested](#8-how-it-was-tested)
9. [What still differs from PAL](#9-what-still-differs-from-pal)
10. [Building it, and what the files are](#10-building-it-and-what-the-files-are)
11. [If you want to try this on another demo](#11-if-you-want-to-try-this-on-another-demo)
12. [Mini glossary](#12-mini-glossary)

---

## 1. The short version

On an NTSC machine the original loads, plays some music, makes a burst of noise and stops before its first picture. The first effect does more work than fits in an NTSC frame, so its interrupts pile up on top of each other until they overwrite memory.

Fixing that revealed the next part, which was broken for a different reason. And the next. Nearly every scene needed something:

- **Hangs**, because code waits for a screen line NTSC doesn't have. Often a one-byte fix.
- **Wrong timing**, because each screen line is 2 CPU cycles longer. Anything from two bytes to a small program that rewrites 6 KB of code at run time.
- **Not enough time**, because an NTSC frame is 13% shorter.

The result now runs from start to credits on NTSC in the VICE emulator. Version 2 also corrects the music, which used to play 20% fast and two thirds of a semitone sharp. Since then the disk is for NTSC only: on PAL, use the original. Version 3 repairs three faults I had overlooked, until a new checking tool pointed at them (see [Version 3](#version-3-three-leftovers)). Version 4 repairs four changes *between* scenes (see [Version 4](#version-4-between-the-scenes)). Version 5 removes a buzz from the speech at the end.

If you only remember three things:

1. **Most fixes are tiny. Finding them isn't.** Many were a single byte.
2. **"It didn't crash" and "it looks right" are different claims.** I mixed them up once, and a whole Christmas tree was missing.
3. **Getting the patch into memory at the right moment was as much work as the patches.**

---

## 2. Just enough C64 to follow along

### The two machines

The C64's video chip, the VIC-II, draws the picture line by line, and the CPU runs in lockstep with it. PAL and NTSC machines have different VIC-IIs:

| | PAL (6569) | NTSC (6567R8) |
|---|---|---|
| Lines per frame | 312 (0–311) | **263** (0–262) |
| CPU cycles per line | 63 | **65** |
| CPU cycles per frame | 19,656 | **17,095** (13% fewer) |
| Frames per second | about 50 | about 60 |
| Horizontal positions | 504 (`$000`–`$1F7`) | **512** (`$000`–`$1FF`) |

Everything in this document follows from that table. Three details are easy to miss:

- **263 is odd, and it isn't a multiple of 8.** 312 is a multiple of 8, of 2 and of 24. PAL code leans on that without saying so.
- **Lines are longer but frames are shorter.** You get 2 spare cycles on each line, which you usually have to waste on purpose. You lose about 2,500 per frame, which you usually can't spare.
- **The line number is 9 bits.** `$D012` holds the low 8 bits, and bit 7 of `$D011` is the ninth. So "line 303" is `$2F` in `$D012` with that bit set, and `$2F` alone means line 47.

There's also an early NTSC chip, the 6567R56A, with 262 lines of 64 cycles. This patch doesn't support it.

### Telling them apart

The classic trick is to look at the last line of the frame:

```asm
-       lda $d012       ; read the line number
--      cmp $d012       ; wait for it to change
        beq --
        bmi -           ; still climbing: go round again
        ; it wrapped to 0, so A = low byte of the last line:
        ; $37 = PAL (311), $06 = NTSC (262), $05 = early NTSC (261)
```

### Raster interrupts

Put a line number in `$D012` and the VIC interrupts the CPU when it gets there. Demos chain these: the handler for line 49 does its job, sets up line 250, and so on around the frame. Break one link by asking for a line that never comes, and the whole chain stops.

### Stable rasters, or "why is there a timer in here?"

An interrupt waits for the current instruction to finish, so a handler starts up to 7 or so cycles late, and the amount varies. For cycle-exact tricks that's hopeless, so demos cancel the wobble. Two methods turn up here:

- **A timer that counts one line.** Set a CIA timer to restart every 63 cycles and its value always tells you where you are in the line. The handler reads it, subtracts a constant, and uses the result to jump into a "slide" of short instructions that uses up the difference.
- **The double interrupt.** The first handler sets a second interrupt a line or two later and then runs only `NOP`s, so the second one arrives within a cycle of where it should. One compare against `$D012` removes that last cycle.

Both have "63 cycles per line" baked in.

### Badlines and sprites steal time

On every eighth line of the picture (a *badline*) the VIC stops the CPU for about 40 cycles to fetch character data. Sprites cost a few cycles each on the lines they cover. Cycle-exact code plans around both.

### Opening the side border

The VIC draws a border around the picture. If you change the screen width bit in `$D016` at *exactly* the right cycle, the chip misses its cue to start the border, and sprites can be shown out there. It has to be done again on every line. One cycle early or late and the border simply closes.

In the numbers I use here (as VICE logs them), that write has to happen at **cycle 56**, on both PAL and NTSC. The *line* got longer, but the cycle where the trick works didn't move. That fact is behind about half of the hard work below.

---

## 3. What kind of disk is this?

I expected a program and found a puzzle box:

- The directory has 21 entries. 20 are decoration, and one is a 2.5 KB packed loader.
- The rest of the demo, nearly the full disk, isn't in the directory at all. The loader (Bitfire) finds it by itself.
- The demo arrives as a stream of dozens of loads, each packed. New parts are loaded while the current one is on screen, and overwrite the older ones.

So there's no single "program" to patch. At any moment, the code you want to fix may not be in memory yet, may be packed on the disk, may be about to be copied elsewhere, or may be *generated at run time* by other code.

One pleasant surprise: the loader already handled NTSC. Only the demo parts didn't.

> **Careful:** never run a disk "validate" on an image like this. It frees every block that isn't in the directory, which here means the demo.

---

## 4. Getting patches into a demo that keeps replacing itself

The rules I set: PAL behaviour must stay the same, and a patch should check the old bytes before changing them. The early patches all do. For the later ones I had to drop most of those checks to save space, and rely on the load count and testing instead.

**Step 1: a new boot file.** It contains the original start-up code byte for byte, plus the PAL/NTSC check above. On anything but a 6567R8-type machine, it just starts the demo.

**Step 2: hand-over patches for the early parts.** Each early part ends with a `JMP` to the next. I point that jump at a small patcher, which fixes the next part in memory and then jumps to it. It works, but every link needs a safe place to live, and by part six I'd run out of them.

**Step 3: a patch engine for the rest.** The loader has three entry points. I hook them and *count the calls*. After load number 27, say, the engine walks through a table and applies every patch marked 27:

```
load number, address, length, bytes...
```

Counting loads turned out to be a wonderfully reliable clock. It doesn't care that NTSC runs at a different speed.

**Step 4: find somewhere to keep it.** This was the real fight. The table needs RAM the demo never touches, for ten minutes, across every part. I recorded VICE's memory maps between all the loads and looked for bytes that stayed untouched. The gaps I found were tiny, some only a dozen bytes long. So the table is a chain of fragments, each pointing to the next, and a small Python program works out the packing.

**Step 5: when that's full too, move in with the demo.** Later patches live in unused stretches of the demo's *own files*, so the loader delivers them along with the part they fix. (On PAL those bytes get loaded too, but nothing ever runs them.) That meant writing a packer for the loader's format, because the changed files had to be repacked and still fit on a disk with almost no free space.

If you take one design idea from here, take the load counter.

---

## 5. The usual suspects: twelve ways PAL code breaks

This is the checklist I wish I'd had on day one.

### 1. Waiting for a line that doesn't exist

```asm
        lda #$2f        ; line $12F = 303
        sta $d012       ; (with bit 7 of $D011 set)
```

NTSC stops at 262, so the interrupt never fires and everything hanging off it stops. **Fix:** a line that exists. `$02` (258) was my usual choice. This was the most common bug of all.

### 2. Waiting for lines that exist, but that you never get to see

This is the sneaky one.

```asm
-       bit $d011
        bpl -           ; wait until line 256 or later
```

It's perfectly legal: NTSC has lines 256–262. But that's only 7 lines, compared with 56 on PAL. If an interrupt at line 255 runs the music, it's still busy when the frame ends. The main program never gets a look at those lines, and waits forever.

**Fix:** skip the wait if it's not needed, or wait for a line you can actually see.

### 3. Timers set to PAL lengths

| Purpose | PAL | NTSC |
|---|---|---|
| One line (63 → 65 cycles) | `$3E` | `$40` |
| One frame | `$4CC7` | `$42C6` |
| Eight lines | `$01F7` | `$0207` |

The timer counts down through zero, so the value is always one less than the length. A wrong frame timer doesn't crash; it *drifts*, which shows up as flicker.

### 4. Jitter constants

Change the line timer and the constant subtracted from it is wrong too. If the result points past the end of the slide, the CPU lands in the middle of whatever comes next. In the snowflake part that skipped the instructions that save the registers, and the interrupt returned into garbage. You find the new value by logging where the handler ends up.

### 5. Loops that count one line per pass

Every pass needs 2 more cycles, and there's never room for another `NOP`. So you replace instructions with slower ones of the *same length*:

| Bytes | Before | After | Gain |
|---|---|---|---|
| 2 | `NOP NOP` (4) | `PHA PLA` (7) | +3 |
| 2 | `BIT zp` (3) | `LDA zp,X` (4) / `LDA (zp),Y` (5) / `LDA (zp,X)` (6) | +1 / +2 / +3 |
| 4 | four `NOP`s (8) | `LDA zp` + `PHA PLA` (10) | +2 |
| 5 | five `NOP`s (10) | `LDA $00xx` + `PHA PLA` (11) | +1 |

Check that nothing afterwards needs A or the flags, and that the "wasted" read isn't from a hardware register, where reading can have an effect.

### 6. Side borders

The `$D016` write must stay on cycle 56, while the loop around it becomes 2 cycles longer. So it matters *where* the 2 cycles go. Put a `NOP` on the wrong side of the write and the total is right but the border is closed.

There's a twist. If sprites stop the CPU at the same spot on every line, that stop re-synchronises the loop, and it may need only 1 extra cycle. Measure, don't calculate.

### 7. Sprites that appear twice

A sprite's Y position is only 8 bits. A sprite at Y=3 matches line 3 and also line 259. On PAL, line 259 is in the lower border or out of sight. On NTSC it's right where the frame ends, and you get a stray bar on the screen.

### 8. X positions run to 511, not 503

A sprite parked "off screen" at X=`$1FF` doesn't exist on PAL. On NTSC it's a real position, and the sprite peeks out. Code that handles negative X by subtracting 8 is wrong by 8 pixels.

### 9. Too much work per frame

There are 2,561 fewer cycles, and the music player runs 60 times a second instead of 50. If one frame's work isn't finished when the next interrupt arrives, a second copy starts on top of the first, then a third, and the stack eats your program.

**Fix:** a "busy" flag. If the last frame's work is still running, skip this one. It's a dropped frame instead of a crash. If it happens all the time, make each frame do less.

### 10. Races that PAL always won

PAL has 49 more lines between the bottom of one picture and the top of the next. Code that updates tables there may finish in time on PAL without anyone having planned it. On NTSC the picture starts while the update is running, and rows show half-old, half-new data. **Fix:** change the update order so it stays ahead of the beam, or switch buffers at a safe line.

### 11. The false match

Setting an interrupt line takes two writes, `$D012` and the top bit in `$D011`. Between the two, the chip compares against a mix of old and new, and it can match the *current* line and fire at once. Close to the frame wrap on NTSC that happens for real. **Fix:** clear the interrupt flag (`$D019`) after both writes.

### 12. Arithmetic that assumes 312

Look for the constant `$38` (312 − 256), row counts that multiply to 312, and tables indexed by line number. The last kind also breaks if it relies on even lines staying even: with 263 lines, a loop of exactly 2 lines sees even lines in one frame and odd lines in the next.

---

## 6. The demo, scene by scene

![First half on NTSC](images/early-parts.png)

### Censor Design logo slides in

*Too much work, wrong line timing.* The logo slides in over a fake BASIC screen, with a delay routine for each column, 41 in all. The routines are generated at run time, so patching them on disk isn't possible. I patched the *generator*, so that each routine comes out one byte and 2 cycles longer. That made them about 42 bytes bigger in total, which no longer fitted, so they start 64 bytes earlier. The rest:

- the line timer and its jitter constant
- the interrupt one line earlier (`$31` → `$30`), then a delay of exactly 50 cycles
- a busy flag, so a late frame gets skipped instead of piling up

That pile-up was the noise and the hang in the original.

### The logo moves into the side border

*Wait for line 268, then 200 lines of PAL-timed code.* The hang was one byte. The effect behind it was not: a long stretch of code with no loop, opening the border on 200 lines, with no spare bytes anywhere.

You can't patch that in place, so a small program moves it. It copies the code upwards in memory, backwards so it doesn't overwrite itself, and slips in 252 bytes at 227 points along the way. Badlines need special care, because the VIC has to stop the CPU in the middle of one particular instruction. In the end all 200 writes landed on cycle 56 in every frame.

This part also needed a busy guard: the work after the effect can take around 6,400 cycles, with about 3,900 available.

### "Proudly presents"

*Suspects 2, 3, 4 and 6 together.* Blank screen, no crash. Two waits could never succeed because of the loader's interrupt at line 255. The music interrupt at line 250 also ran into the next frame and delayed the sprites from line 49 to about line 60, so it moved to line 220. The border loop needed just 1 extra cycle.

### C= logo, rotating logo and title text

*Interrupt at line 303.* It moved to 260.

### Snowflakes

*Interrupts at line 283 in three places.* One is in code the part generates while running, so it's patched just after it's generated. Add the timer and its constants, and an exit that waited for lines it could never see.

### Plasma and transition

*A row at line 301; bars past the end of the screen.* The list of rows is built at run time, so a small helper ends the list early if a row falls below the NTSC screen.

### Sleigh ride, moon and village

These mostly worked once the transition before them did. The end of the ride still flickered, though, until version 4.

### 3D maze

*The flicker.* The sky should be solid blue and the floor cyan, but they were swapping places. My first fix made the interrupt chain run every frame instead of every other frame, and it still flickered. The real cause was a separate *frame timer*, still set to PAL's length, so the split drifted through the picture.

### The tree room

*A wait at the exit.* The maze ends in a room with a pixel-art Christmas tree. It showed up fine, but the way out waited for lines NTSC's interrupts were covering, so it now checks a different line. The fade that follows was broken until version 4.

### The polygon Christmas tree

![The polygon tree, before and after](images/tree-before-after.png)

*The one I missed.* Straight after the pixel-art tree comes a second one, made of spinning shapes with a star and candles. The code ran and nothing crashed, so I said it worked. It showed a plain blue screen. Two causes:

- Setup waited for the bottom of the screen, which an old interrupt was hiding. It took about 25 frames, by which time the border had closed over everything.
- When sprites bunched up at the bottom, the sprite multiplexer ran past line 262, waited a full frame, and skipped the step that keeps the border open.

![Second half on NTSC](images/late-parts.png)

### Koch snowflakes

*One hanging wait on the way out.* One byte.

### Ornament globe

*8 lines × 39 rows = 312.* The most elegant break in the demo. A timer fires every 8 lines to set up the next row of the picture. PAL's frame is exactly 39 of those, so once started it stays in step with the screen forever, for free. NTSC's 263 lines are 32 rows *and 7 lines*, so the rows slip on every frame until the CPU crashes.

No constant fixes that. Now both timers are restarted every frame, from a point where the CPU is on an exact cycle. The frame update also needed a guard, and the buffer switch moved from line 0 to line 24.

### Squeeze-out

*Interrupt lines past 262.* Moved.

### Greetings sphere

*The longest code of all.* About 6 KB without a loop, opening the border on 201 lines, plus code elsewhere that *writes into it* to change the text. A relocator adds a `NOP` before every `STX $D016`, then corrects every address that points into the moved code.

An animation step costs around 2,100 cycles. PAL has room for 3.0 per frame, NTSC for about 1.3. So the scroll speeds are scaled to 7/16, and the scroll lengths are halved so that the scene lasts about as long. One sprite at the left edge moves 8 pixels, because of suspect 8.

### Colored squares

*Interrupt at line 303, and a ghost.* After the line fix, a stray bar was left at the bottom: a sprite at Y=3 showing up again at line 259. Those now sit at Y=7, and the colors are blacked out around the wrap.

### Gift box

*Two hanging waits and a double interrupt.* Four delays needed 1 or 2 more cycles each, all done with same-size replacements.

### "When all your wishes come true"

*Everything at once.* The words slide through both side borders. The border write was landing on cycle 34 instead of 56. It needed a rewritten sync routine, a new constant, 1 more cycle per line, new off-screen positions and no "minus 8".

Words still jumped now and then. That was a race (suspect 10): the position table was updated top row first, while the beam was heading for the same row. Updating the rows in reverse cut the collisions from 107 to 3 in 2,867 reads.

### The final picture and the speech

*A sample player that counts lines.* It plays one sample every 2 lines and picks its code from a table indexed by line number. On NTSC the loop needed 4 more cycles, and because 263 is odd, it landed between table entries in every second frame. An `AND #$FE` solved that, or so I thought.

*The buzz (version 5).* The human heard a loud buzz under the words. On every eighth line the graphics chip pauses the CPU for about 43 cycles, and the player takes a shorter path there to make up for it. PAL has an even number of lines, so with a sample every 2 lines that pause always falls in the same place. With 263 lines it moves by one line every frame, and in every second frame the short path came one step too early: 25 samples per frame were 43 cycles off. Now each frame gets exactly 131 samples. The odd line's 65 cycles are spread over 13 samples in the hidden part of the screen, 5 cycles each, so every frame is the same, as on PAL. It took a 4-byte detour and 13 changed bytes in the player's line table. The speed is about 7,838 samples a second, compared with 7,819 on PAL.

### The music (version 2)

On NTSC the tune was wrong twice. It played 20% fast, because it's called once per frame, and it was 65 cents sharp, because the sound chip runs off the computer's clock, which is 3.8% faster. That's enough to sound off key, not just quick.

- **Pitch:** every frequency in the player's tables is multiplied by 0.963: the notes, the slides and their targets, the sweeps and the vibrato depths. Vibratos that are stored as a fraction of the note correct themselves.
- **Speed:** every sixth call does nothing, so the tune gets 49.9 calls a second. PAL gets 50.1.

I'd left the speed alone in version 1, believing the scenes were timed to the music. They aren't. Measured in seconds, the scenes already changed within about 11 seconds of their PAL times, and only the music ran ahead. At normal speed the two are together again.

It cost one new bug. In the polygon tree, the lighter music calls shifted the timing just enough to hit a race that had always been there: an old interrupt was still pending when the frame routine switched interrupts back on, the sprite list ran early, and the routine took its end for the start of another frame. The tree vanished instead of sinking out of view. Clearing the pending interrupt fixed it (7 bytes).

### Version 3: three leftovers

![PAL, version 2, version 3](images/version-3.png)

*Left: the original on PAL. Middle: version 2 on NTSC. Right: version 3 on NTSC. Top: the drifting logo. Bottom: "Proudly".*

I had called version 2 finished. Then I wrote a tool for PAL programmers that runs a program on both machines and compares what the code did, and tried it on this disk. It found three things.

- **The drifting Commodore logo was cut off at both side borders.** It should slide across the whole width. This scene opens the side borders with a loop that still counted 63-cycle lines. Every line now has 65, and every border write lands on its cycle.
- **The letters of "Presents" sat in a pile at the left edge** while "Proudly" flew in. They wait at X=`$1FF`, which doesn't exist on PAL and is visible on NTSC (suspect 8). They wait at `$1C8` now. This took 2 bytes.
- **The short tune over the first Commodore logo was still too fast and too high.** It has a music player of its own, which I'd missed when I corrected the main tune. One interrupt drives both the tune and the scene, so skipping every sixth one slows both: 5.28 seconds, compared with 5.27 on PAL and 4.41 before.

The logo fought back. My first version had perfect timing and showed bits of garbage around the logo, for two reasons:

1. *The next file on the disk borrows from this one.* Packed files save space by saying "copy those bytes from over there", and over there was the code I'd just changed. Two of my new bytes got copied into the routine that calculates the logo's path. That file is now packed again, against the new code.
2. *Some frames were nearly full.* When the logo moves on by a whole character, the frame needed 16,890 of its 17,095 cycles, and I'd added a few hundred. One frame didn't finish, the next one started on top of it, and the drawing never recovered. A faster copy loop (14 cycles for each character instead of 16) fixed that, with 460 cycles to spare. It draws the same picture as the old one at all 3,705 positions I tried.

Both packed files had to stay within their old size, because other data follows them directly in memory. They do. One of them fits exactly.

### Version 4: between the scenes

![The way out of the tree room, versions 3 and 4](images/version-4.png)

*The way out of the tree room, on NTSC. Top: version 3. Bottom: version 4.*

Two of these were spotted by the human watching: the end of the sleigh ride flickered, and the way out of the tree room fell apart. So I went through the scene changes frame by frame next to PAL, and found two more.

- **End of the sleigh ride.** The picture closes from the top and bottom, one step per frame. The code recognized a new frame by waiting for line 256 or later. NTSC has only seven of those, and the music interrupt usually covers them, so many frames went by without closing the picture. It now waits for the start of the next frame (5 bytes).
- **Tree room to polygon tree.** The fade was driven by an interrupt at line 309, which never came. The room lost its colors in the wrong order, and the music stopped for 21 frames. The interrupt is now at line 24, out of sight. That made one more change necessary: the strips at the sides are now recolored behind the beam, or they'd stay gray for a frame.
- **Black bars rising on blue.** My own helper cut the list of bars off at the last NTSC line, but the entry it cut also held the color for the top of the screen. So the top flipped between blue and black. The cut entry now takes over the right color, and the frame's music call and list update survive the cut.
- **The gift box appearing.** Between its four steps, a striped or gray square flashed up for one frame. Recoloring the box takes up to 70 lines, starting at line 255. PAL finishes that before the next picture, NTSC doesn't. During the fade it now starts at line 192, just below the box.

Making room for that nearly broke the demo: the patch table grew 13 bytes into live code, and the show stopped two scenes later. The build now refuses to put the table on top of anything.

The cut-off look of the "S" in PRESENTS, by the way, is the font. It fills its sprite to the edge, on PAL too.

### Credits

*13 rows × 24 lines = 312.* The credits are sprites, reused in 13 rows that exactly fill a PAL frame. NTSC gets 11 rows (264 lines), a wrap constant of `$07` instead of `$38`, and new start lines. The false match (suspect 11) showed up here too. The fix needed 3 bytes and there was no room, until I spotted a `JMP` to the very next instruction, which does nothing. Thank you, whoever left that there.

---

## 7. Snafus

These cost more time than the actual bugs.

**I said the tree worked. It didn't.** I'd checked that its code ran and the demo moved on. Someone watching it noticed there was no tree. Now a scene counts as working only when it has been *seen* and compared with PAL.

**One screenshot can't show flicker.** That's how the maze got past me. Take several frames in a row.

**The screenshot that lied.** A line of the credits looked garbled. VICE had stopped in the middle of a frame, so the picture was half one frame and half the next. Before fixing a glitch, check that it's there in the frames before and after.

**My patch table appeared on screen.** I'd put it in memory that no code ever touched. But the *video chip* was displaying that memory as a blank sprite, and my table showed up as a row of dashes. "The CPU doesn't use it" isn't the same as "nobody uses it".

**The patches that quietly weren't there.** One table fragment sat in what the gift box uses as a picture buffer. It got overwritten, the chain broke, and every later patch silently did nothing. I was debugging the *effects* of patches that weren't even in memory. Since then: dump the memory and check every byte first.

**Free memory on PAL isn't free on NTSC.** (Version 1.) The music played about 20% faster, so by any given scene the song is further along and reads different data. My "unused" gaps were song data that PAL simply hadn't reached by then. I ended up running the music player in a small 6502 emulator to learn every byte it would ever read.

**The boot file ate itself.** As it grew, its copy loop started to overwrite the part it hadn't copied yet. Several builds crashed far from the cause. The build now stops with an error if anything outgrows its space.

**Right instruction, wrong side.** On the sphere, adding the `NOP` *after* the border write gave correct line lengths and closed borders. It had to go *before*.

**Someone jumps into the middle of your hook.** I replaced an instruction at `$02D5` with a 3-byte `JMP`. The end of the demo calls `$02D7`, the last byte of that jump.

**The log that remembered.** VICE *adds* to an existing log file. I spent a while puzzled by numbers from two different runs mixed together. Delete the log first.

**"Same as last time" isn't "right".** The log showed the music stopping for 21 frames in the tree room. The version before did the same, so I let it pass. PAL didn't. It took the user to spot the broken scene.

**Right on average.** The speech at the end had the correct speed and all its samples, and it buzzed. I'd checked the average and never the spacing.

**Zeros aren't always empty.** The demo's files have runs of zeros that look like free space. The packer may be using those zeros as source material for later data, and my changes broke unpacking until my packer learned to avoid it.

---

## 8. How it was tested

Everything ran in VICE 3.10 (`x64sc`), without a window and at full speed.

- **Compare with PAL.** For almost every bug, the question "what does PAL do here?" was quicker than reading code. Log the same addresses on both machines and look for the first difference.
- **Log the beam position.** VICE can note the line and cycle of every hit on an address without stopping. One text line per frame makes drift jump out. If a write sits on cycle 56 on PAL, it should sit on one cycle on NTSC too.
- **Try the fix by hand first**, then put it on the disk.
- **Look at the pictures**, several in a row, next to PAL.

Final checks on this version:

| Check | Result |
|---|---|
| NTSC, both 65-cycle models in VICE, start to credits | runs through |
| Version 2 music, 20,000 player calls compared with PAL in an emulated 6502 (`cmpmusic.py`) | every note within 4 cents, all other sound registers identical |
| PAL: order of all 76 loads compared with the original, including its restart (version 1 only) | the same |
| Version 3: border writes in the drifting-logo scene, both models | the same cycles in all 281 frames |
| Version 3: opening tune compared with PAL in the emulated 6502 | every note within 0.4 cents, all other sound registers identical |
| Version 3: order of all loader calls compared with version 2, both models | the same |
| Version 4: the four scene changes, frame by frame, both models | clean, and in the same steps as PAL |
| Version 4: order of all 59 loader calls up to the credits compared with PAL, both models | the same |
| Version 4: skipped music frames compared with PAL | 9 single frames up to the credits; the 21 in a row of version 3 are gone |
| Version 5 on a real NTSC C64 (after 2026-12-26) | "for all I can tell flawless" |
| Versions 3 to 5 on an Ultimate 64 | **not tested yet** |
| Rebuild from this folder | identical disk |
| Original disk image | unchanged |
| Ultimate 64 in NTSC mode (version 2) | runs; not checked scene by scene |
| Sound, by ear (version 2, on the Ultimate 64) | much better than before, "still a hair off" |
| Real 1980s NTSC C64 (version 2) | runs; looks and sounds even better than on the Ultimate 64 |
| Version 5: the speech, both models | all 19,200 samples as on PAL, 130 or 135 cycles apart; the buzz near 2 kHz is about 13 dB weaker in a recording |
| Version 5: order of all 59 loader calls up to the credits, both models | the same as PAL |
| Denise emulator (version 4), by eye | looks good, apart from the buzz in the speech |
| Other emulators | **not tested** |

If you try it on a real NTSC C64, that would be news to me too.

---

## 9. What still differs from PAL

What could be improved, with starting points for whoever wants to try, is in [TODO.md](TODO.md).

- **The music skips one call in six** to keep PAL speed. Notes can start up to a frame later than an even beat would have them.
- **Versions 2 to 5 don't suit PAL machines.** The music would be slow and flat there. Use the original.
- **No restart after the credits.** PAL loops back to the beginning. NTSC stays on the last picture with the music playing, because the patches are used up by then.
- **The start takes about 12 seconds longer**, on both PAL and NTSC, because the new boot file isn't packed.
- **The Censor Design logo slides in less smoothly.** It moves in every second frame instead of every frame, and a thin line flickers through it as it goes. Found on December 30, after version 5.
- **The scrolling greetings run at about half the speed,** and the outlined snowflakes stay on screen about twice as long.
- **A word in "wishes" may jump for one frame** on rare occasions.
- **A few faint dots at the bottom of the colored squares** on newer NTSC machines (the 8562 chip). That chip shows a light dot when a color register is written, and my color blanking at line 259 is in view.
- **The oldest NTSC C64s** (6567R56A) aren't supported. The demo runs unpatched there, so expect the original problems.

---

## 10. Building it, and what the files are

You need the original disk image, [ACME](https://sourceforge.net/projects/acme-crossass/) (the assembler), Python 3 and zsh.

```bash
./build.sh ORIGINAL.d64 OUT.d64
```

The original must have this SHA-1: `386ca0420beab04149b0ab11f814dc5c5e93b1fe`

| File | What it does |
|---|---|
| `ntscfix.asm` | The new boot file: NTSC check, patches for parts 1–6, the first relocator. Heavily commented; start here |
| `engine.asm`, `helpers.asm` | The load-counting patch engine and its small helpers |
| `patches_base.json` | Every patch for the later parts: load number, address, bytes |
| `static.json` | A helper stored directly in a demo file, the "Presents" fix, and version 4's fixes for the sleigh ride, the tree room and the gift box, version 5's for the speech |
| `globe.asm`, `sphere.asm`, `wsync.asm` | Fixes for the globe, the sphere and the "wishes" sync |
| `mkglobe.py`, `mksphere.py` | Assemble those and add them to the patch list |
| `gen_table.py` | Fits the patch table into the free gaps |
| `maps.tar.gz`, `musmap.py`, `cpu.py` | Which memory is really free: VICE's maps, plus the emulated music player |
| `music.py`, `cmpmusic.py` | Corrects the tune; compares it with the original |
| `opening.py` | Version 3: pitch and speed of the short opening tune |
| `logo.py`, `logocopy.asm` | Version 3: the drifting logo, with a packer for its two files |
| `v1/` to `v4/` | The files that differ in version 1 (`..._NTSC-wip7.d64`), version 2 (`..._NTSC_v2.d64`), version 3 (`..._NTSC_v3.d64`) and version 4 (`..._NTSC_v4.d64`). To build one, copy its files over the ones here |
| `TODO.md` | Known leftovers and where to start |
| `CHANGELOG.md`, `writeup-material/` | What changed in each version, who noticed it, and pictures and sound of it |
| `bflib.py`, `static.py` | Read, unpack, repack and replace the loader's files |
| `mkdisk.py` | Writes the finished disk |
| `orig_0810.bin` | The original start-up code, unpacked |

---

## 11. If you want to try this on another demo

1. **Work on a copy**, and note the original's checksum.
2. **Watch the whole thing on PAL first**, and make a list of scenes with screenshots. You can't notice a missing tree if you don't know there was one.
3. **Get code dumps from memory**, not from the disk. Everything's packed or generated.
4. **Search for the easy ones:** `$D012` values with the top bit set, `BIT $D011 / BPL`, `$3E` and `$4CC7` in timers, `$38` in compares. More than half of the patches for the later parts sat next to something a simple search finds.
5. **Fix hangs first.** You can't judge timing in a scene you can't reach.
6. **Then the line timing, then the time per frame, then the cosmetics.**
7. **Decide early how patches get into memory.** If the demo loads as it plays, count the loads.
8. **After every fix, watch from the beginning again.** Changing one scene can break the memory another one relies on.
9. **Keep PAL working**, and test it too.

And be patient. Behind each fixed hang there's a scene nobody has ever seen on NTSC. That's the frustrating part, and also the fun part.

---

## 12. Mini glossary

| Term | Meaning |
|---|---|
| **Badline** | A line where the VIC stops the CPU for about 40 cycles to fetch character data |
| **CIA** | The C64's two timer and I/O chips, at `$DC00` and `$DD00` |
| **Double buffering** | Drawing the next picture out of sight, then switching to it |
| **IRQ / NMI** | Interrupts. The CPU can postpone an IRQ, but not an NMI |
| **Jitter** | The few cycles of uncertainty in when an interrupt handler starts |
| **Latch** | The value a timer starts again from each time it runs out |
| **Multiplexer** | Code that reuses the 8 hardware sprites further down the screen |
| **Raster** | The line the VIC is drawing right now |
| **Relocator** | Here: code that moves other code and corrects the addresses in it |
| **Trackmo** | A demo that loads from disk while it plays |
| **VIC-II** | The C64's video chip |

*Merry Christmas, in 50 or 60 Hz.*

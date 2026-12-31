# Edge of Disgrace, NTSC: changes

**Real hardware:** on 2026-12-27 the user reported that the test disks so far look fine on a real NTSC C64 (which disks and scenes wasn't said).

## Version 1.0 (2026-12-28), first release

`../EdgeOfDisgrace_NTSC_v1.0/`, package `../NTSC-fix-releases/edge-of-disgrace-ntsc-v1.0.zip`.

- Same files as disk 0 test 2 (`8946e69f...`), side 1a test 15 (`ed3975fa...`) and side 1b test 8 (`beeb488c...`), under new names.
- **Confirmed by the user: all three disks on the real NTSC C64, "worked flawlessly".**
- All three rebuilt from this folder: identical. `patch.sh` and `patch.html` give the exact files; a wrong file is refused. `patch.bat` not tried on Windows.
- Scanner over the whole chain (1,010 s, against the originals): nothing "will break" or "probably", four hints "worth a look" (`writeup-material/v1.0/`).
- Not tried on an Ultimate 64. No screens or sounds were compared for the picture editor on disk 0, which is unchanged.

## Side 1b, test disk 8 (2026-12-28)

`EdgeOfDisgrace_1b_NTSC_test8.d64`, sha1 `beeb488c19b7467fde675fbb8bf6f8f386a21f61`. Two repairs in scene 9. Tested in VICE only.

- **Big star: bottom cut off** (found by the user). The star has 9 rows of sprites, the new list showed 7: the limit was taken from the original's code, where 7 counts the interrupts after the first two rows. The check of all 323 pictures looked for gaps and jumps and called them clean; a missing end is neither. Now height and size are compared with PAL (about 9,680 pixels on both): `checks/side1b/scene9/area.py`.
- **White flash after the star: one music call lost** (1/60 second). The closing picture's first interrupt waited for the next frame.
- Known: when the star leaves at the top, its topmost row goes up to 20 lines early, in lines an NTSC C64 doesn't show; an emulator with full borders may show a flat top there.

## Side 1b, test disk 7 (2026-12-28): side 1b complete

`EdgeOfDisgrace_1b_NTSC_test7.d64`, sha1 `5f464b77e471980272e148a865b9a54e4f49b2ab`. Adds scene 8 (green box, rope, letter columns, three dot figures) and scene 9 (small stars, big green star, closing picture, where the demo stays). There is no scene 10. Test disk 6 was confirmed by the user on a real C64. Test 7 is tested in VICE only.

- **Scene 8, green box and rope**: line loops padded from 63 to 65 cycles, lower lines kept inside the NTSC picture, sprites left of the picture 8 positions further right.
- **Scene 8, dot figures**: PAL calculates and draws one picture per frame and needs 97% of it. NTSC now gets five pictures in six frames, the speed of the music. The next pictures are calculated ahead, so there are three sets of generated code instead of two; drawing moved into the interrupt below the picture; the masks are put into the drawing code by the calculation, which makes drawing about a quarter shorter. The third set goes where the figures leave memory free, partly below the I/O chips.
- **Scene 9, small stars**: the original waits for "line 256 or later" after music and motion. PAL has 56 such lines, NTSC 7, and they were over: the demo hung.
- **Scene 9, big star**: 7 rows of 4 sprites from two sets. The interrupt list and the way over the frame's end were made for 312 lines. New list builder and row interrupts for 263.
- **Scene 9, closing picture**: the interrupt for line 0 was set after the music call, when NTSC had passed that line. The music ran at about half speed there. Now line 20.
- Checks: 15 pictures of the dot figures compared in memory with PAL at the same step: 13 identical, two differ in 2 and 4 bytes. Every frame of the star (323 pictures, `ntsc` and `newntsc`) without a gap or shifted row. Scene changes frame by frame. Drive at 297, 300 and 303 rpm, both models. Closing picture run on for 2.5 minutes. Scanner, 325 seconds: nothing in "will break".

### What went wrong on the way (all found before delivery)

- The star's list had one position with an interrupt in line 263, which doesn't exist: crash after 24 frames.
- Rows shown with the next row's picture: the list index already points at the next entry inside the handler.
- The star's row interrupts cut the music in two. The music now comes first and the list is built one frame ahead.
- **Half-speed music in the closing picture** passed the comparison with PAL, because every call that came was right. Only a long run with the distance between calls showed it. The scanner had it, too ("misses frames").

## Side 1b, test disk 6 (2026-12-28)

`EdgeOfDisgrace_1b_NTSC_test6.d64`, sha1 `c2e1e38e513a2563ae4b049e0786a807f2a2f8b9`. Adds scene 6 (box, "Booze" zoomer with blue balls) and scene 7 (falling box, then the full-screen patterns: green dots, blue checkerboard, eyes), and repairs the box of scene 5. From scene 8 on it is still the PAL code: after the eyes the demo stops on a green screen. Confirmed by the user on a real C64 (2026-12-28).

- **Scene 5, box: extra line at the left** (found by the user). Two causes: a sprite placed for PAL's 504 positions per line left 8 columns beside the box's line, and its limit was 8 too high.
- **Scene 6, zoomer**: drawing takes longer than an NTSC frame. It now runs as a job the interrupts can break into, with the picture change in the interrupt and the path prepared ahead. When it falls behind, it takes a step of the path without drawing it, so scene and music stay together.
- **Scene 6**: gray 8-pixel block at the top left in a quarter of the frames: the write that starts a new character row came 6 cycles later than on PAL.
- **Scene 7, falling box**: first interrupt in line 16 instead of 0, line delays 2 and 4 cycles longer, lower edges kept inside the NTSC picture.
- **Scene 7, patterns**: drawing fits (about 15,000 of 17,095 cycles), but music and drawing together don't always; nothing is drawn in the frame without music. The change to the bridging tune waited for one exact music position and was missed when the scene came late; now "reached or passed".
- Tunes 15 (hex) and 19 (hex) corrected in pitch and speed, and the small player that bridges the change of tune.
- Checks: 3941 music calls on `ntsc` and `newntsc` leave the same SID registers as PAL (pitch within 15 cents, 241 calls between 9 and 15). About 1740 frames of the zoomer and all 1119 of the patterns captured. Drive at 297 and 303 rpm: scene 8 is reached at the same time within 0.2 s.
- Scanner against the original, 244 seconds: nothing serious. Two hints in the converted scenes, both harmless: $630E is a lower edge moved on purpose, and the write at $1F5B moves by a few cycles on PAL too (left border, before the picture; no torn line in the captured frames).
- Known: while the box of scene 6 swings in (2 seconds, and 4 frames in scene 5), an emulator shows 8 columns at the far left in the neighbor's color. By the chip's documented picture limits a real NTSC C64 doesn't show them.

### What went wrong on the way (all found before delivery)

- **The zoomer hung** now and then: the job blocked interrupts for a moment, and the first line's stabilizer waits for its second interrupt in a `JMP` to itself.
- **Broken balls**: another routine kept a value inside the moved code by absolute address (`SAX $0AD8`).
- **Striped texture**: the extra code sat in $1C10, which looked empty because the table there contains zeros. Moved to $1E10, checked with load and store traces on both systems.
- **"0 frames with the strip" was wrong** for scene 5: the check ignored the outermost columns. The new check (`nob.py`) lists every place where two colors meet without a black line.

## Side 1b, test disk 5 (2026-12-27)

`EdgeOfDisgrace_1b_NTSC_test5.d64`, sha1 `ed388f0a762c071cf3c0ce2d1a87f0195874d95c`. Repairs four faults the user found in scenes 4 and 5 of test 4. Tested in VICE only.

- **Scene 4, one broken frame every 96 frames (about 1.6 seconds).** The scroller moves the color RAM in the last frame before it changes screens. When a frame without music fell between the two, the colors moved one frame early. The step is now done in that pause frame.
- **Scene 4, gray line in the left border at the logo's top part (line 80).** One of the eight scroll positions keeps a cycle of jitter, and the earlier of its two timings was too early. Delay one cycle longer there.
- **Odd note at the start of scene 5, and rough music in the zoomer.** While the box fills the screen, the drawing interrupt cut the music off after one voice, and the music was called again before it had finished. From then on the tune's voices no longer fitted together. The drawing now starts at line 28 or later (lines 13-40 aren't shown on NTSC), after the music.
- **Zoomer:** the interrupt that moves the balls starts at line 12 instead of 0. It used to cut into about 70 of 1145 music calls in the middle of a voice.
- Checks: every music call from the tune change to the end of the zoomer leaves the same SID registers as on PAL (pitch converted), 1981 calls in each of 6 runs at 297 to 303 rpm on both chips. Scene 4: 900 consecutive frames on each chip without an outlier (test 4: 8).
- An emulator with full borders shows a few lines of border above the box while it is at full height. A real NTSC machine doesn't show those lines.

### Why test 4 passed its checks

Pictures were taken now and then, not of every frame, and the music check counted calls instead of comparing what they wrote. Both checks are now tools (`checks/side1b/scene5/odd.py`, and `sidcmp.py` in the skill).

## Side 1b, test disk 4 (2026-12-27)

`EdgeOfDisgrace_1b_NTSC_test4.d64`, sha1 `11ef06661b6bc490fa886f09a14cb09bd2b435fe`. Adds scene 4 (box, the big scrolling woman and robot picture with the logo) and scene 5 (box with colored panels, texture zoomer with green balls). From scene 6 on it is still the PAL code. Tested in VICE only, not on real hardware.

- **Scene 4**: line loops for 65 cycles in the box and the logo strip; nothing moves in the frame without music; tunes 0C and 0D corrected in pitch and speed.
- **Scene 4, change of tune**: the new tune starts at a music position, whether it is loaded or not. PAL has 4.4 seconds to spare, NTSC 2 at 300 rpm, 0.4 at 301, and at 303 the demo hung. Now the change waits until the tune is unpacked.
- **Scene 5, box**: line loops, lower edge kept inside the NTSC picture, sprites left of the screen placed for 512 instead of 504 positions, right edge covered up to where NTSC's picture ends.
- **Scene 5, zoomer**: calculating the zoom took more time than NTSC leaves. The path and a small table are now prepared up to four frames ahead in the main program; the interrupt only draws. 152 single steps a frame became 38 table lookups. 4590 cases equal to the original's arithmetic (start position rounded to 4/256 pixel). 1056 frames drawn for PAL's 1055, none lost.
- Drive at 297 to 303 rpm on `ntsc`, 297 and 302 on `newntsc`: scene 6 is reached every time, no music call missing. Scanner: no problems in scenes 4 and 5 (its hint at $A066 is scene 6).
- Known: for a few frames of the box up to 3 pixels at the far right have the neighbor's color. An emulator also shows 8 pixels at the far left that the real chip should not show.

### What went wrong on the way (all found before delivery)

- **The zoomer crashed in some runs only.** The first interrupt waits in 13 `NOP`s followed by a `JMP` to itself. On 65-cycle lines the second interrupt came while the `JMP` ran: three possible delays instead of two. Two more `NOP`s.
- **Rows of letters under the texture while the color bars run.** A table had moved, but its address was hidden in a plain `LDA #$5E`.
- Two routines switched by the low byte of their address landed in different pages. The assembler now checks that.
- The first try at the box's right edge made it worse; measuring the sprite positions showed the real cause.

## Side 1b, test disk 3 (2026-12-27)

`EdgeOfDisgrace_1b_NTSC_test3.d64`, sha1 `efd9a9bd66f47d9e06b1b6065fdbb493c335124f`. Adds scene 3: the tiled "Booze" picture that zooms, scrolls and changes color. From scene 4 on it is still the PAL code. **Confirmed by the user on the real NTSC C64** ("so far looks good").

- **Stopped at its start**: it waited for line 256, which the box's interrupt always hides on NTSC. Now it waits for the next music call.
- **Drawing** (part 08): music, then drawing, took until line 4-10 of the next frame on PAL. On NTSC that would be line 51-57, and the picture starts at 51. Now drawing comes first (done by line 44) and the music last.
- **Upper edge**: line timer 63 to 65 cycles, its starting loop, and the delay constant ($32 to $34).
- **Speed**: nothing moves in the one frame in six without music. 1267 frames for PAL's 1056, exactly 6:5.
- **Lost music calls**, found by counting all of them: about a dozen in the pauses around scene 3 (new code, never delivered), and 16 between 14 and 18 s, before the video. **Those 16 are in test disks 1 and 2 too**: the music there dragged a little. Both handlers aimed at a line that a long music call had already passed.
- No music calls lost any more, except one at the change to scene 2 (the original's handover also skips a beat of 1.8 frames).
- Drive at 297, 300 and 303 rpm, `ntsc` and `newntsc`. Pictures at the same step match PAL. Scanner: one hint at the change to scene 3 ($8139), a false alarm: the box moves there, on PAL too.

### What went wrong on the way

- The part grew by 143 bytes and its packed file ran past $FFFF. It packs tighter than the original, so its end can stay.
- The routine moved out of the way was overwritten by sprite data the scene writes first. Only its first and last third move now (77 bytes, below $3B80).

## Side 1b, test disk 2 (2026-12-27)

`EdgeOfDisgrace_1b_NTSC_test2.d64`, sha1 `776302e5038623cd30901021e181ebfd9a9d9b46`. Adds scene 2: opening box with color bars, plasma, closing box with bars. From scene 3 on it is still the PAL code; the closed box vanishing at the end is where scene 3 starts. Tested in VICE only, not on real hardware.

- **Boxes** (parts 04 and 07): line loop 2 cycles longer, moved to free memory with its self-modified operands. All delays set until every write lands on PAL's cycle (all 289 and 558 frames steady). The test for "line 250 reached" at the box's lower end is now "249 or later".
- **Strip at the far left**: sprites that leave the picture on the left are placed 8 pixels further on PAL (X counts to $1F7). On NTSC that left a sliver of the box in the border. The "8 less" is gone, in both boxes.
- **Plasma, lines** (part 05): the line code is made at the start, 60 bytes for two lines; now 62.
- **Plasma, calculation**: 200 lines of picture and about 5000 cycles of work behind it (calculation 4000, music up to 1200) don't fit into NTSC's 3800. Shortened from about 100 to 42 cycles a character: one sum picks the character of the first column, a second sum of packed steps picks what the other three add. Same result as the original for all 127,792 positions, and in 700 simulated frames. Every frame is done by line 42; the next picture starts at 45.
- **Speed**: everything stands still in the one frame in six that has no music call, so boxes and plasma move at PAL's speed.
- Pictures taken at the same step on PAL, `ntsc` and `newntsc` show the same picture. Drive at 297, 300 and 303 rpm. Scanner: no problems up to the end of the scene.

### What went wrong on the way

- The first short plasma was right in 95% of the pixels and looked jagged. Cause: the original adds with the carry set, so every start value was one too low. With that, one table gives the exact result.
- Its table ended with a value at $3FFF, which the VIC shows in the opened border: black vertical lines during the opening box. The packing weights are chosen so that the last entry stays unused.
- Two slips of our own: a patch one byte too far, and a 2-byte skip in front of a 3-byte instruction.

## Side 1b, test disk 1 (2026-12-27)

**Scene 1 confirmed by the user on the real NTSC C64, side 1b started on its own.**

`EdgeOfDisgrace_1b_NTSC_test1.d64`, sha1 `9d9327611ed1a5abe9efefca29b75f8c87b9ea19`. Loader, music and scene 1 (video: face, eye, Earth). From scene 2 on it is still the PAL code, so broken bars after the Earth are expected. Tested in VICE only: alone, from side 1a test 15 (`ntsc`, `newntsc`), drive at 297, 300 and 303 rpm.

- **Loader**: same fault and same change as on 1a. The video has its own copy of the byte transfer ($4193-$41D4) that leaves X at another value: the repaired loop needs X = 8 on entry, on both ways in ($4156, $4193). Without it the video never started; with one of the two it showed shifted pictures.
- **Music**: new player on this side ($9000). Notes, slides ($986D) x 0.9634, one call in six left out (wrapper $9F20, counter $9F3D). Compared over 9000 calls: 0.1 cent, only drum noise differs a little.
- **First interrupt** on line 272 moved to line 5.
- **Torn rows** (found in the pictures, not by the scanner): the picture is stretched by choosing the badlines with $D011. A row handler sometimes writes $D011 twice, and the second write must come after the VIC has claimed the line. On NTSC (2 cycles more per line) 2126 of 7630 came at cycle 12, just before it, and the rest of the frame fell apart. One NOP in front; a spare byte was there.
- **Disk pace**: with 60 interrupts a second a block takes 33-35 ms instead of 28-32, just over the limit, so the drive loses 3-6 extra turns per picture and the zoom froze for up to 0.4 s at the end of each. Now it leaves out every other step whenever the steps left don't cover the blocks left. No freezes; the video takes about 26 s instead of 24 for nine pictures.

## Test disk 15 (2026-12-27)

**Confirmed by the user on the real NTSC C64 (Ultimate II+), started from disk 0 test 2.**

`EdgeOfDisgrace_1a_NTSC_test15.d64`, sha1 `ed3975fa817b1d849c133193d51bbfccc8d8203a`. Fixes a crash the user found on a real NTSC C64 (Ultimate II+ as the drive), starting from disk 0: after the hand, when the plasma behind the star should begin, the screen filled with characters and the demo stopped.

- **Cause, our own**: each frame of scene 3 takes the last star out of the line code and puts the new one in. The original draws first and removes later. When the calculation moved behind the picture (test disk 4), removing came first, so the very first frame used the two pointers $68-$6B before anything had set them. They held what scene 2 had left. If they pointed at $FFFF, the interrupt vector was overwritten.
- In VICE test disk 14 always had harmless leftovers there ($FFEF, $7FFF), from disk 0 and on its own. Test disks 4 to 9 crash in VICE when started from disk 0. The checkerboard's height in the user's video shows a disk from 10 on, so a real C64 can leave other values.
- **Fix** (part 07, 17 bytes, same size): both pointers are set to three spare bytes before the scene starts.
- Checked: with $FFFF put into the pointers by hand, disk 14 shows the user's screen, disk 15 plays on. Only part 07 changed (6 sectors). From disk 0 the demo runs through to the eye at the end of the side. The start of every scene (71 script steps) was searched for the same mistake: none found.
- Not the cause, tested on the way: starting memory, drive speed (240 to 303 rpm), a RAM expansion, the VSP bug, timers, loader timing.

## Test disk 14 (2026-12-27), side 1a complete up to FLIP DISK

`EdgeOfDisgrace_1a_NTSC_test14.d64`, sha1 `4bcc38603bb9e19dd37f25a67f4f4e280b703e3f`. New: the user asked for everything up to the disk change in one go. The side now runs from start to FLIP DISK.

- **Scene 13, textures in an odd window** (parts 31, 32): timers and loops for 65 cycles. The code of the ornamental frame was laid out again at $89A0, because one extra cycle has to go before the sprite fetches and one behind.
- **Scene 14, solid shapes** (part 33): display timing, color fades and the tune change. From here on the skip counter is at $8C29; later parts overwrite the old one at $9F3D.
- **Tune in part 35**: corrected pitch and speed.
- **Scene 15** (parts 36, 37, 38): closing bars, a face in three sizes, then the face rotating and zooming over the whole screen.
  - The largest face has 58 rows of 4 lines instead of 64 (3 rows less at the top and at the bottom).
  - The rotating face has 27 rows of 8 lines instead of 33. It turns around the same center.
  - 38 plays recorded music (register values per frame); those are corrected too.
- **Scene 16, the eye** (parts 36, 39): on PAL, FLIP stands above the picture and DISK below. Both places are outside an NTSC picture, so the words blink side by side below the eye.
- **Older fault, repaired** (part 2B, between scenes 11 and 12, in all disks since 13): when a music call took long, the next frame was dropped, 10 times in 1.3 s. Its interrupt moved from line 0 to line 16.
- Three changes between scenes lost one music call each; it's now made by hand.

Measured in VICE:

- Whole side from the start on `ntsc`, `newntsc` and `ntsc` at drive speeds 297 and 303: reaches FLIP DISK each time. From scene 11 to FLIP DISK 229 s, PAL 227.5 s: one call in six left out gives 49.86 calls a second, PAL has 50.12.
- `$D016` and `$D017` writes of the rotating face and the eye's frame at PAL's cycles on both chips (1-2 cycles apart where the sprite fetches end).
- Disk change simulated in VICE with the original side 1b: the eye closes, the bars open, its first parts load. Side 1b itself isn't converted.
- 25 pictures of scenes 1-11 are identical to test disk 13b; scene 12 is a few frames further on, since no music calls are lost before it. Building from this folder gives the same file.

**Known:** one music call is lost at the start of scene 12's scroller. In the closing side bars the outermost 8 pixels at the far left stay uncovered; a TV doesn't show them.

**Not tested on real hardware, sound not checked by ear.** Worth a look there: whether FLIP DISK sits high enough to be read on a real TV.

### What went wrong on the way

- The rotating face was black at first though every measured frame was perfect. Only the first frame was wrong, but it closed the border, and that scene never reopens it.
- Two extra cycles per line, right everywhere else, closed the side border there: the sprite fetches end one cycle earlier, so one is enough.
- The largest face was garbage because a patch hit the high byte of an address instead of the low byte.
- The ten dropped frames were in test disks 13 and 13b. Those were checked scene by scene, not across the change. Counting every music call over the whole side found them.

## Test disk 13b (2026-12-27), side 1a only

`EdgeOfDisgrace_1a_NTSC_test13b.d64`, sha1 `614c42aab7b2c94fff0e7600291d52c1e90d9471`. Replaces test disk 13. Only scene 11 (checkerboard floor) changed.

**Noticed by the user:** black vertical bars in the floor, both while it scrolls and while it pans. They were in the third row of tiles, in about 13 of the 16 floor positions.

- **Cause:** the floor has 16 display routines, one per position. Groups of register writes run across several lines, and an NTSC line is 2 cycles longer, so the writes drifted. The delays between groups couldn't correct that.
- **Fix:** pauses inside the groups as well. `dp11.py` finds the best timing of a routine exactly (dynamic programming), `join11.py` combines the 16 routines, which share code. Rule from the pictures: changes on the visible part of a line may never come earlier than on PAL.
- **Room:** `floor11.py` lays the code out again. What doesn't fit travels in empty screen rows and is moved to $1100 at the scene's start, where 18 variants of shared subroutines are made as well.
- **Time:** the variants cost 120 cycles per frame. Won back by moving work into a wait before line 251 and by shorter color code.
- Parts 26, 28, 33 and 34 are packed before the floor now; the disk has 0 free sectors. Packing parts 07, 0C and 35 again would free 3.

Measured in VICE:

- All 16 routines write at exactly the calculated cycles.
- 64 steps in a row: 62 identical to PAL. 49 steps across the scene: 45 identical on `ntsc`; on `newntsc` 7 more differ, by 1 or 2 pixels. The other differences are whole tiles one fade step earlier or later.
- No frame skipped, also at drive speeds 297 and 303. The calculation ends at line 142 at the latest, as on test disk 13; the next display starts at line 144.
- Scroller of scene 12 steady for 1,535 frames on both chips. 12 pictures of earlier scenes identical to test disk 13. Building from this folder gives the same file.

**Not tested on real hardware, sound not checked by ear.**

### What went wrong on the way

- Our report for test disk 13 said "at most 155 of 48,000 pixels differ". True, but those pixels were all in one row, plainly visible. The number was judged, not the place.
- A build that matched PAL pixel by pixel skipped 2 of 2,403 frames. Only the check of every frame showed it.
- The shorter color code cleared the carry flag that a later SBC relied on: a new one-pixel vertical line. Repeating all picture checks after the last change found it.
- The same code was first one byte too long and overwrote the next instruction.

## Test disk 13 (2026-12-27), side 1a only

`EdgeOfDisgrace_1a_NTSC_test13.d64`, sha1 `4c6407ae44274d0eea380e8717fcf4b83d16b08a`. New: scene 11 (checkerboard floor) and scene 12 (moving lines, logo, zooming scroller, closing band).

- **Floor, part 25**: line code for 65 cycles; its delay chains were worked out with a model of the display (`model11.py`, `gen11.py`).
- **Lines, part 2C**: the scene starts above the picture instead of below it. The lines glide 18 lines inward at the end, to where the smaller scroller begins.
- **Scroller, part 2D**: one picture line costs one full line of computing time, so the text is 16 to 84 lines tall (PAL up to 124). Width unchanged. Position and height are decided first, the picture is worked out after that.
- **Closing band, part 2F**: starts at the edges of the NTSC scroller and joins PAL's path within 32 steps. Its lower edge stops at line 259 (PAL 295).
- **Music, parts 2E and 30**: corrected pitch and speed. 2E is a copy of the tune that plays at $B100 while 30 is loaded, so it has its own wrapper; both share the skip counter.
- Parts 26, 28, 33 and 34 are only packed tighter.

Measured in VICE, `ntsc` and `newntsc`:

- Floor: against PAL, at most 155 of 48,000 pixels differ at the same step. (Misleading: they are concentrated in one row; see test disk 13b.)
- Scroller: all 1,535 frames keep the same cycles; no calculation runs into the next display (closest: 52 cycles). One frame in six repeats the picture, as planned. Same at drive speeds 297 and 303.
- Music: 0.12 and 0.14 cents off in the middle, at most 15 cents; all other sound registers as on PAL.
- Logo to end of scene: 13.6 s, PAL 13.3 s.
- `ntsc` and `newntsc` differ only in color shades (at most 2 pixels otherwise), in nine pictures.
- Earlier scenes: 22 pictures identical to test disk 12b. Building from this folder gives the same file.

Known:

- A black strip, 7-8 pixels wide, at the far left of the scroller. NTSC shows more there, and no sprite is free to fill it.
- The biggest text is less tall than on PAL.
- Scene 13 starts but isn't converted.

**Not tested on real hardware, sound not checked by ear.** PAL not supported.

### What went wrong on the way

- A second picture buffer crashed: the memory that looked empty ($AA everywhere) was the scroller's texture. `writeup-material/test13/scene12b_twobuffers.asm` is that attempt.
- Upper and lower border stayed closed after the scene's start had moved.
- Every sixth frame began 8 cycles early: a value that the display counts down was set by the movement step, which is skipped then.
- The side border needed the two extra cycles split, one before and one after the $D016 write.
- The lines had a 7-pixel gap at the right after a sprite had moved. The sprite that had drawn the figures fills it now.
- Closing band: first tried with PAL's path, it jumped 19 lines in one frame. Its very first frame uses values stored in the program, not the table.

## Test disk 12b (2026-12-27), side 1a only

`EdgeOfDisgrace_1a_NTSC_test12b.d64`, sha1 `07bcb41b079b826f85c707414d712d42d2dd205e`. Replaces test disk 12, which stops for good on the empty box after scene 10.

- Our fault: the new code in part 1F began at $FCC3, the last byte of the color table. That byte ($FF) is the "lines finished" flag for $F609. The code now begins at $FCC4. Nothing else changed.
- Scene 11 now starts, but isn't converted: flashing border colors and ragged floor lines.
- Found while starting on scene 11. The checks of test 12 ended before the handover; "reached $F609" was taken for "scene over". A scene is only done when the next one starts.

## Test disk 12 (2026-12-27), side 1a only

`EdgeOfDisgrace_1a_NTSC_test12.d64`, sha1 `3a66a010c913380eb8b8a645f43acdf56a59c144`. New: the tenth scene (two gas mask portraits), with the lines that build the frame before and after them.

- **Lines, part 1F**: music first, then the movement; no step when the music call is skipped.
- **Portraits, part 20**: the display code sets the colors twice per text row, with a character fetch forced in the middle of the line. It has two cycles more per line, which makes the part 448 bytes longer. The scene has new code for finding the exact cycle, and draws its wipe differently: rows that are still black aren't displayed, which leaves the time for loading and drawing.
- **Wipe, adaptive**: every music call makes one step due. Before each half row the program looks at the raster line, and leaves the rest for the next frame when it's late.
- **Music, parts 22 and 24**: corrected pitch and speed. The tune changes at the same places in the music as on PAL.
- Parts 21, 23 and 25 are only packed tighter, to free sectors near by.

Measured in VICE, `ntsc` and `newntsc`, same results:

- Both portraits, 56,304 pixels each: no pixel different from PAL.
- 29,813 text rows: both `$D011` writes always on cycles 14 and 7, as on PAL.
- No frame runs into the next one, at six drive speeds from 297 to 303 turns a minute.
- Music: 0.25 and 0.07 cents off in the middle, 99% within 2.7 and 6.5 cents. One fast slide in the second tune ends up to 68 cents too high for less than a second (steps can only be whole numbers).
- Scene from $F600 to $F609: 41.2 s, PAL 40.8 s.
- Pictures of the earlier scenes at eight moments are identical to test disk 11's. Only parts 1F, 20, 22 and 24 have new contents. Clean rebuild identical.

Known: when the first portrait has gone, the black box is 2 lines shorter at the top and 6 at the bottom for one frame. Cause not found; all registers have their normal values.

**Not tested on real hardware, sound not checked by ear.** Scene 11 (checkerboard floor, $1800) isn't converted. PAL not supported.

### What went wrong on the way

- Small black blocks in both pictures, for two reasons. A timer interrupt met the setup code while the I/O area was off, and its write to $D021 went into the program under it. And the start of the picture jittered by one cycle.
- After the second wipe the program was 40 steps behind and did them all in one frame, 1,800 cycles too many. It now adds them up in one go.
- Between the portraits another long interrupt starts. In one frame it met a music call begun at the old, lower position. It showed only at some drive speeds. The main program now goes on one frame later.
- The part unpacks onto itself: 448 bytes longer, it crashed until its packed file ended 448 bytes higher.
- Tables below the KERNAL ROM read as ROM during loading.
- One free sector far away on the disk made loading a second longer.

## Test disk 11 (2026-12-27), side 1a only

`EdgeOfDisgrace_1a_NTSC_test11.d64`, sha1 `32dcaf5a2e1eae5545f249b3af6a4f814c9beca2`. New: the ninth scene (hexagon picture with plasma in two windows), including its wipe in, wipe out and the shrinking outline.

- **Wipes, parts 1A and 1D**: the windows are drawn with a character fetch every four lines, forced in the middle of the line. All delay loops are longer (65 cycles per line). No step when the music call is skipped.
- **Plasma, part 1C**: the program writes its own display code, 32 groups of four lines for each of two pictures. Every group is now 127 bytes instead of 122, with 8 or 9 cycles more. The 320 bytes that takes come from moving the interrupt code from $0E00 to $AE00 and a table to $AF00.
- **Plasma, length**: a pair of pictures takes longer on NTSC (20.0 pictures a second, PAL 23.3), so each pattern shows 66 pairs instead of 81. The movement is about 15% slower than on PAL, and the scene keeps the length of its music.
- **Outline, part 1E**: line loop 2 cycles longer. Erasing, moving and drawing the largest outlines needs about 8,250 cycles, and NTSC has about 7,300. The first 46 steps of the movement are now calculated before it starts (0.3 s) and only copied while it runs.

Measured in VICE, `ntsc` and `newntsc`, same results:

- Wipes: 4,260 forced fetches, all on cycle 22 as on PAL. Plasma: 866 frames, first fetch always line 118, cycle 22. Outline: 9,154 lines, all on cycle 50. $D020 only in the border's blanking.
- Outline: 102 frames in a row, none lost.
- Scene from $0800 to the outline's end: 34.0 s, PAL 34.1 s.
- Enlarged pictures of the windows and of the strip left of them look the same as PAL's.
- Pictures of the earlier scenes at six moments are identical to test disk 10's. Only parts 1A, 1C, 1D and 1E differ. No sector used twice, none free. Clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** Scene 10 (part 1F on) isn't converted. PAL not supported.

### What went wrong on the way

- The strip left of the windows had wrong colors although every write was on PAL's cycle. In the first three columns after a forced fetch the video chip takes the color from the low digit of the next instruction's opcode. The original has `LDX #` ($A2, red) there, the first version had `LDA (zp,X)` ($A1, white).
- Delays called with `JSR` came out one or two cycles short on some lines only: the two pushes ran on while the video chip was already claiming the bus for sprites. These delays are entered with `JMP` now.
- Marks above the left window: new code had been put in an "empty" area that is really an empty sprite.
- Small dashes above the window: the first $D017 write came one cycle late.
- One byte patched at the wrong offset turned a store into something else and stopped the scene's setup.

## Test disk 10 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test10.d64`, sha1 `584ca631d12bf2add04f290bc0a97deab68a21c4`. Two faults seen by the user on a real NTSC C64 with a 1702 monitor (photo in `writeup-material/test10/`): a red stripe at the right edge of the checkerboard, and the checkerboard sitting too high.

- **Stripe, scene 1**: our fault. To save time, the outer two columns on each side weren't calculated, because VICE's normal window doesn't show them. The 1702 does. All 52 columns are back, as on PAL. The code that used their memory now moves to $A1DB after the setup, over code that is no longer needed.
- **The same fault in scene 4**, found by looking at all scenes with VICE's full border: three columns of garbage. They're back, and the last 8 pixels, which even the original never fills (PAL can't show them), repeat their neighbor.
- **Position, scene 1**: 8 lines lower. Borders in VICE's full window: 36 above and 47 below (before: 28 and 49; PAL: 42 and 54). A small interrupt on line 50 keeps a text row from being fetched too early.
- **Scene 2, box**: starts exactly where the checkerboard ends and glides to its place in 14 steps. Its first frame used a wrong height in all earlier versions; corrected.
- **Price**: checkerboard 174 lines instead of 180, scene 4 144 instead of 152.

Measured in VICE, `ntsc` and `newntsc`: checkerboard 49.6 pictures a second (before 49.5), picture start always on line 59, cycle 11; box 11,384 border writes, all on cycle 52; scene 4 665 frames without a fault, calculation done by line 43 as before. Checks of scene 3 repeated, scenes 5 to 8 unchanged, scene 9 starts at the same time. Only parts 01-04, 08 and 09 differ. No sector used twice, none free. Clean rebuild identical.

**This version hasn't been on real hardware yet.** Scene 2 itself still sits high (31 lines above, 60 below); only its opening was changed.

### What went wrong on the way

- With the columns back, the original's two halves of the calculation ran straight into each other again, and tables were written during the picture. The count of pictures per second was too good to be true (79) and gave it away.
- Moving the picture by 8 lines fetched the wrong text row; shortening scene 4 by 8 lines made text characters appear below it.

## Test disk 9 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test9.d64`, sha1 `2cbb3dba408a855080e02e4ae40e8995ff400b9f`. New: the eighth scene ("Booze" picture with four plasmas) and the outline's second pass behind it.

- **Opening, part 18**: like scene 7, the lower edge ran from line 298 and now passes over the end of the frame. Frame interrupt on line 16, no step when the music call is skipped.
- **Plasma, part 19, display**: 12 rows of 8 lines, each with a second character fetch and a second set of colors in the middle. Line timer 65 cycles, 10 cycles more in front of each row, 2 more in the first.
- **Plasma, calculation**: needs about 11,300 cycles, and NTSC has about 9,400 between the last row and the first. In every frame two other rows pause (one of rows 0-5, one of rows 6-11). Each row moves in 5 of 6 frames, which is PAL's speed, and every frame has the same work. Pausing rows only get back the colors of their upper half, from extra code at $F400.
- **Page crossings**: reading the tables cost up to 1,216 extra cycles a frame. Each half row's index and offsets are now shifted against each other (`gen8.py`): at most 662, same picture.
- **Changeover**: the loop for a new plasma was rewritten, and each plasma is 8 steps shorter, so the scene keeps PAL's length. Start values as on PAL.

Measured in VICE, `ntsc` and `newntsc`, same results:

- All $D011/$D018 writes of the rows: 1,669 frames, always on one cycle, the same one as on PAL for the two that matter in each row. $D020 only in the border's blanking.
- 18,048 rows shown: upper colors always restored in time, except in the one empty frame before each plasma, where nothing is visible.
- Seven moments of three plasmas look the same as on PAL.
- Scene from $1403 to $EA06: 28.0 s, PAL 28.1 s. The next scene waits for its music again.
- Outline, second pass: 85 steps, no drawing interrupted. When scene 9 starts, all picture memory is identical to PAL's.
- Checks of scenes 1-4 repeated, no new faults. Only parts 18 and 19 differ from test disk 8. No sector used twice, 1 free. Clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** Scene 9 (part 1B on, hexagons) isn't converted: its picture appears and then breaks up. PAL not supported.

### What went wrong on the way

- First version: a late step was simply finished in the next frame. Speed and timing were right, but some color bands had blocky steps. The lower half of a row overwrites the upper half's colors, so every row must be written again in every frame, moving or not. Found by enlarging a picture and comparing it with PAL; no trace showed it.
- Two pausing rows were still too slow: the calculation ended up to line 210, and the last row needs it by line 186. Straight-through code, shifted tables and the colors-only code brought it to line 175 (five single frames up to 193).
- A `BIT` byte used to skip a 3-byte instruction: it skips only two. Crash.
- The program that counted finished frames lost log lines and reported deep nesting that wasn't there. The stack pointer settled it.

## Test disk 8 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test8.d64`, sha1 `10a63b89bbddb915d16d31872899579488949bd3`. New: the seventh scene (face in profile, squares) and the black outline that leads to scene 8.

- **Face, part 16**: the opening's lower edge ran from line 293 to 250, and NTSC ends at 262. It now passes over the end of the frame (lines 12-0, then 262-250), and the frame interrupt moved to line 16. No movement or color change when the music call is skipped. Two delays adjusted for the border writes.
- **Outline, part 17**: line loop 2 cycles longer, start of the loop retuned. Each movement is calculated one step ahead, behind the interrupts. A step that can't be drawn in time waits, and the frame without music catches up. The picture ends right after its last line instead of on a full text row (up to 12 lines saved).

Measured in VICE, `ntsc` and `newntsc`:

- Scene from $4B00 to $8000: 23.4 s, PAL 23.3 s. Outline from $8009 to $EA00: 1.6 s on both.
- Outline: 9,171 lines per model, every write on PAL's cycle (46, 54, 19). 82 steps in 115 frames, none lost, no drawing interrupted by the picture.
- At the end, bitmap, screen, sprites, positions and tables are identical to PAL's memory.
- 35 pictures over the whole outline: no stray line (`linechk.py`).
- Border writes of the face: cycles 63-5 and 3-11, outside the visible picture.
- Checks of scenes 1-5 repeated, no faults. Only parts 16 and 17 differ from test disk 7. No sector used twice, 3 free. Clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** Scene 8 (part 18) starts but isn't converted: it stays black and white. PAL not supported.

### What went wrong on the way

- $8248 looked like a constant and is a variable: the first line's index, written by the program itself. Overwriting it made the picture always start at the top.
- Frames without a new step left the interrupt one line too low, because the first interrupt raises $D012 by one and the end of a step used to set it back.
- The filler in the line loop changed a byte the drawing used. At full size the picture interrupts the drawing, and one line was drawn in the wrong place and stayed.
- Ending the picture early looked perfect in the traces and gave a double line and thin stray lines on screen: $D011 has to be set back at once. After that, 3 of 35 pictures still missed half of a line, found only by a program that counts lines.

## Test disk 7 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test7.d64`, sha1 `6b7d4faf1d9d6567e2ce9be9e0e3ab6203c5ad43`. New: the sixth scene (turning block, lower half of the face, plasma tube, block again).

- **Block, parts 0F and 15**: same line code as part 0B at other addresses, converted by the same generator. No movement in a frame whose music call is skipped.
- **Face, part 10**: three delays one loop longer. **Part 0D (scene 5) corrected, too**: the bottom edge of its window wrote its border color on cycles 60-61, up to two cycles early. Test disk 6 had this fault.
- **Tube, part 11**: like the cloth, two display buffers of 128 lines and two sets of drawing code, drawn behind the interrupts. PAL's extra drawing code for tubes that start above the window is replaced by 16 lines that write nowhere.
- **Two more tunes (parts 13 and 14)**: slide tables scaled by 0.9634; they use the corrected note table of part 01 and its counter for the skipped calls.
- **Loading**: both tunes now travel unpacked inside part 11 instead of being loaded during the tube. The interrupt changes the tune at the exact music time.
- **Sync**: each color set of the tube is 18 of about 320 steps shorter, so that scene 7 starts with its music.

Measured in VICE, `ntsc` and `newntsc`:

- Tube: 1,163 frames per model, every line write on its cycle ($D021 63, $D011 7, $D018 12; PAL 62, 8, 12), 0 faulty frames.
- Drawing compared offline with PAL's code, 768 steps of 128 lines: 98.6% of the lines identical, nearly all others one pattern row off.
- Pictures per movement step: 298 of 300, 289 of 299, 233 of 284. The third color set therefore shows about 41 new pictures a second, PAL 50. The speed is right.
- Music in the running demo, 1,173 calls: waveforms identical, median pitch error below 0.3 cents, 49.9 calls a second.
- Changeovers: 90 pictures, no torn border line. Scenes 1-5: earlier checks repeated, no faults.
- No sector used twice, 4 free. Clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** Scene 7 (part 16) starts at the right time but isn't converted: it stays black and white. PAL not supported.

### What went wrong on the way

- The tube crashed after two pictures. The drawing template came from the cloth and had a branch that skips 8 bytes; here it must skip 5. Large traces (one of 1.5 GB) didn't show it, a run in the small 6502 model did in a second.
- The first complete version changed the tune 2.5 s late: the drawing left the loader almost no time, and part 15 took 11.3 million cycles instead of 3.3. Reading part 14 early and unpacking it later was no help, because the unpacking alone took 16 million cycles. Only carrying the tunes unpacked worked: copying them needs a small part of that.
- Between those versions the interrupt would have started a tune that was only half unpacked. Checking the time of the last written byte showed it.

## Test disk 6 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test6.d64`, sha1 `adc8e0ab89949c6fdbe8fb4e814682d0445843d4`

New: the fifth scene (parts 0B, 0D, 0E: the turning block with the face on it, then the cloth between eyes and mouth), and a fault at the end of the fourth.

- **End of scene 4 (part 09)**: test disk 5 hung there. *Correction: it was said to stop because scene 5 wasn't converted. In fact two interrupts saved their registers in the same three bytes ($E0-$E2). While the plasma fades out, one long calculation is still running when the second interrupt comes, so the main program lost its A register and waited forever.* The second interrupt now uses $E4-$E7.
- **Turning block (part 0B)**: line code for 65 cycles, no movement in the frames without a music call. It starts with the height of the NTSC plasma (bottom line 201 instead of 247) and joins PAL's curve after 64 steps, so the change from scene 4 shows no jump.
- **Black lines around the face (part 0D)**: two delays 5 cycles longer.
- **Cloth (part 0E)**: PAL draws the next cloth between two pictures, up to 10,700 cycles; NTSC has about 8,000. Now there are two sets of the 128-line display code and two sets of drawing code. One is shown while the other is drawn, behind the interrupts. All 128 lines are kept.
- PAL's separate drawing code for the top edge is gone (no room). Drawing starts 16 lines higher and those lines go nowhere. In the frames compared, up to 4 single rows among the top 16 therefore show a neighboring row of the texture.

Measured in VICE (`ntsc`, `newntsc`):

- Cloth: about 1,130 frames on each model, all $D011/$D018/$DD00 writes on PAL's cycles (8, 0, 12); two start positions one cycle apart, like PAL.
- 907 steps, 871 pictures: 36 pictures show two steps at once. Pattern and color changes come at the same steps as on PAL.
- Pixels against PAL: 4 of 5 pictures in one stretch identical, one differs in 18 pixels; three dense pictures differ in 148-280 of about 46,000, all in the rows named above.
- Block: 445 frames, 1,101 upper and 1,053 lower edges, all outside the visible picture; the same on both models.
- Scenes 1-4 as before: 49.5 pictures a second; 11,366 border writes, 0 wrong; plasma of scene 3 0 wrong lines on both models; scene 4 665 frames, 0 faults on both models.
- Parts 01-04, 06-09, 0B, 0D, 0E and boot differ from the original. No sector used twice, 5 free. Clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** After this scene the sixth starts and falls apart (not converted). PAL not supported.

### What went wrong on the way

- The block moved only every second frame: the rebuilt code was some bytes shorter, and a jump from outside still went to the old address of its end.
- The cloth's lines were steady but wrong: about a line late, with the bank switched on cycle 58 instead of 12, so each line showed data of the one before. The cloth looks noisy on PAL too, so the picture alone didn't give it away. The comparison of cycles with PAL did.
- A short black dash above the upper line: $D011 written 4 cycles too early.

## Test disk 5 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test5.d64`, sha1 `fc8bf143a7a332369084a89cca7d8d98c92dedb2`

New: the fourth scene (part 08, the box that shrinks and opens again, and part 09, the two full-width plasmas with "Booze" and "Design" below).

- **Box** (`scene4a.asm`, `scene4c.asm`): its height slides from the window of scene 3 to the plasma's height, so nothing jumps at either end. The wide phase, with sprites in the side borders, is rebuilt for 65 cycles. The new code is loaded with part 07, at $0900.
- **Plasma** (`scene4b.asm`): 152 lines instead of 198, 35 bytes of code per line instead of 34. Three columns outside the visible picture are no longer calculated. The movement comes after the music and stops in the frame without a music call.
- The logos sit directly below the picture, as on PAL.

Measured in VICE (`ntsc`, `newntsc`): 665 plasma frames on each, no line off its cycle; no calculation running into the picture; about 50 new pictures a second, as on PAL. All ten wide box frames have every border write on cycle 52. Plasma lengths 5.6 and 5.5 s, PAL 5.6 and 5.5 s. Scenes 1 to 3 rechecked with their own checks: 49.5 pictures a second, 11,366 border writes in place, 1,011 plasma frames without a fault. Parts 08 and 09 are new in the list of changed parts; no sector used twice, clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** After this scene the demo stops on an empty pink frame: the fifth scene (part 0B on) is not converted.

### What went wrong on the way

- A leftover patch byte changed an interrupt address: the plasma never started.
- The exact-cycle check seemed fine, because a bad line two lines later swallowed the wobble. Measured right behind the check it was wrong. It sat where the chip fetches sprites; it now runs one line earlier.
- Rubbish characters below the picture: the row counter advances 40 characters on every line of this effect, not on every eighth, so the picture's height decides which rows follow. 152 lines land on the blanked rows.
- Tiny dots at the box corners: `$D017` written on cycle 15 scrambles the sprite data. PAL writes on 17.
- Two garbage frames at the start of the first plasma: a counter still had scene 3's value, which made a table read cross a page and take one cycle more. Only the frame-by-frame strip showed them.

## Test disk 4 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test4.d64`, sha1 `e6f34fcc4a171a5e31f5d52c0fb8e49e14e5e5e3`

New: the third scene (part 06, the window closing and opening behind the star, and part 07, the plasma with the star), up to the start of the fourth (part 09).

- **Window** (`scene3a.asm`): line loops rebuilt for 65 cycles, height 164 lines instead of 196, color band adjusted. The upper and lower border are opened by a separate small interrupt at line 249, because the picture ends earlier than on PAL.
- **Changeover from scene 2**: scene 2 is told to skip its last calculation, which leaves one frame to open the borders.
- **Plasma** (`scene3b.asm`): 166 lines instead of 198. The calculation moved behind the picture. The division for the star's size is now a table (`starq.py`), checked against the original routine for all 127 widths.
- **Star**: full width, height times 13/16. A little flatter than on PAL. The loose black squares at its tips are in the original.
- **One cycle of wobble removed** at the start of the plasma. The original has it too; here it left no margin.
- When a color change makes the calculation late (measured: about 25 of 790 frames), the plasma keeps its last picture for one frame.

Measured in VICE (`ntsc`, `newntsc`): all 1,012 plasma frames have every line's $D011 write on the same cycle, no fault; no calculation still running when a picture starts; all 300 window frames on time and steady. Scene length 22.0 s, PAL 22.0 s. Scenes 1 and 2 rechecked: 49.5 pictures a second, all 11,366 border writes in place. Only parts 01-04, 06 and 07 differ from the original (and the boot file), no sector used twice, clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** The fourth scene (part 09) and everything after it is not converted.

### What went wrong on the way

- First run: all-green screen instead of the window. One instruction still read an address that had been moved.
- The changeover hung: it waited for lines in which scene 2 was always calculating.
- Moving the whole plasma one cycle later to complete the frame's corner broke the lines next to the star in some frames (a striped band) and showed garbage below the picture. Now only the first line is later and the second gives the cycle back.
- On the Mac `P06.bin` and `p06.bin` are the same file: the build overwrote the saved original. It now always reads the original disk.

## Test disk 3 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test3.d64`, sha1 `4cfb1851cae19e182a4024cfe8ebd9cb4b0f9fca`

- **Opening box of the second scene repaired.** On test disk 2 its left and right edges were torn. Found by the user, with three screenshots.
- Cause: the loop for the tall part of the box had been tuned while its branch crossed a memory page, which costs one cycle. Later edits moved the code, the branch no longer crossed, and every line became one cycle short.
- The loop is now tuned without a page crossing, and the build stops if the box loops or any delay loop cross a page.
- Checked with `boxchk.py`: all 10,308 border writes on cycle 52, on `ntsc` and `newntsc` (test disk 2: 7,682 of 8,742 wrong). Pictures through the whole transition on both models.
- Rechecked: scene 1 rate, loads up to part 07, part 07 in memory identical to PAL, disk sectors, clean rebuild. **Not tested on real hardware.**

### What went wrong on the way

- The final measurement for test disk 2 already showed the drift (cycles 52, 51, 50, 49 on lines 69 to 72) and was read as "steady". The pictures taken for the final check didn't include the box. The new check counts wrong writes instead of listing the most common ones.

## Test disk 2 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test2.d64`, sha1 `7516c4e692e7374dc725666f7bde98d560ca4f54`

New: the second scene (part 03, zoomer with the hand, then the star), complete up to the load of the third.

- **Opening box and zoomer**: line loops rebuilt for 65 cycles. *Correction: the statement here that all border writes were steady was wrong; the edges of the box were broken. See test disk 3.*
- **Picture 160 lines instead of 192**, centers moved. The height tables of hand and star (part 04, $8200 and $8A00) are scaled by 160/196 so that the whole figure still fits. They look a little flatter than on PAL.
- **Two pattern rows** ($5000 and $5400) instead of one: the next one is prepared while the other is on screen, and one $D018 write selects it.
- **Calculation runs behind the interrupts**, and movement is counted separately, so speed stays right when a picture is left out.
- **Time slices for the loader**: one frame in six belongs to it until part 06 is in memory, then a double share while the star is prepared.
- Color memory below the picture set to blue: leftovers from scene 1 showed as black dashes.
- Scene 1: some helper routines moved to make room, no other change.

Measured in VICE (`ntsc`, `newntsc`): 41.6 new pictures a second while loading, about 45 with the star; PAL 48. Scene length 20.3 s, PAL 20.4 s. Music: one call in six skipped, as intended. Scene 1 still 49.5 pictures a second. Part 07 in memory identical to PAL. No disk sector used twice; only parts 01-04 differ from the original. Clean rebuild identical.

**Not tested on real hardware, sound not checked by ear.** After the scene the picture turns white, then green: the third scene is not converted. PAL not supported.

### What went wrong on the way

- The packed part 03 is loaded while scene 1 runs. My larger version overwrote scene 1's code (black screen). It may not start below $B2A9; `repack.py` now checks that.
- The scene looked finished but never ended: the calculation used all the free time and the loader starved.
- The black dashes were first blamed on sprite pointers and character sets. They were color memory.
- For one or two frames at a time, blue blocks replaced the upper frame line. Single screenshots had missed it, 18 frames in a row showed it. Cause: the moved center gave the hand's tallest sizes a negative first line, and the picture was drawn over the frame. Scaling the height tables fixed it.
- Preparing the star took 1.5 s instead of 0.6 s until the loader's share was doubled there.
- Thin lines at the fingertips in some screenshots were not a fault: VICE had stopped in the middle of a frame.

## Test disk 1 (2026-12-26), side 1a only

`EdgeOfDisgrace_1a_NTSC_test1.d64`, sha1 `2f942604b2938ed98ac119ed643e72978dc33862`

- **Loader** (5 places, same size): longer steps for the NTSC clock.
- **Music, part 01**: note table and slide table scaled by 0.9634, one call in six skipped. Offline comparison of 3000 calls: median 0.1 cents off PAL, worst 5.2; 49.9 calls a second against 50.1; all other sound registers identical.
- **First scene, part 02 (checkerboard zoomer)**:
  - Line loops rewritten for 65 cycles. Border write on cycle 55, $D011 on cycle 64 (last of the line), the rest after the sprite fetches.
  - PAL needs about 6070 cycles between two pictures, NTSC has 4100. The calculation now runs behind the interrupts and is shown when it's ready. Picture 176 lines instead of 196, two columns fewer on each side (outside the visible picture). Result: 49.5 new pictures a second, PAL has 50.
  - Two bad lines now fall below the picture: they fetch a blank screen from bank 0.
  - Left border sprite moved from X $1E0 to $1E8.
- Tested in VICE, `ntsc` and `newntsc`: 7 loads, scene lasts 14.3 s (PAL 14.1 s), memory of the loaded parts identical to the files. **Not tested on real hardware.** PAL not supported.

### What went wrong on the way

- A same-size loader patch seemed impossible: moving code by one byte had left the loop's branch pointing at its old target. Correcting the branch made it work.
- The left border sprite was "invisible" because the patch hit its Y instead of its X. That also shortened the sprite fetches by two cycles, so a loop tuned at that moment was wrong once the sprite was back.
- 180 lines gave 44.6 pictures a second, 176 lines 49.5.

## Disk 0, test 1 (2026-12-27)

`../EdgeOfDisgrace_0_NTSC_test1.d64`, sha1 `d37149e8fb62116ba77cc19c75968de04d7ffa73`. For use with side 1a test disk 14, which needed no change.

Found by the user: disk 0 is the real start of the demo. It asks for disk 1, side A and then plays an opening that isn't seen when side 1a is started directly: a turning star, three portraits, the Booze Design logo, "Proudly presents" and the title picture. About 47 s, then side 1a goes on as usual.

- On NTSC the original stops with a black screen after the disk change: same loader timing fault as on side 1a. With only that repaired, the opening stops on a white screen.
- Interrupts on lines 272, 288 and 304 don't exist on NTSC. The list of interrupts for the star (7 rows of 8 sprites) is worked out anew for 263 lines.
- The pictures set their next interrupt after the music call; on NTSC line 0 was over by then. It's set before the call now.
- Two waits for line 256 or later would never end, because the interrupt at line 250 hides lines 256-262.
- The star was drawn every third frame, which left the unpacker too little time: the second portrait faded in half unpacked. It's drawn every fourth frame now, with steps 11.7% larger, so it turns at the same speed.
- Star rows that start in lines 0-5 of the next frame have a sprite Y of 0-5, which matches at lines 256-261 already. They are set on their own line now.
- Music: 459 of 2759 calls left out, notes and slides times 0.9634, median 0.4 cents off, all other sound registers identical to PAL (checked offline).
- Checked in VICE from disk 0 to FLIP DISK: ntsc, newntsc, drive at 297 and 303 rpm. The opening takes 47.5 s, 47.2 s on PAL.
- Not changed: the note and the soundtrack player on disk 0 (they run on NTSC, music 19% too fast and 65 cents too high), the editor and its two pictures (menu comes up on NTSC, not tested further).

## Disk 0, test 2 (2026-12-27)

`../EdgeOfDisgrace_0_NTSC_test2.d64`, sha1 `8946e69fa3ac1dc4785313c8a2519e38ac3d8399`. Opening identical to test 1; only the 167 sectors of the note and the soundtrack player differ.

- Both ran on NTSC already, with the music 19% too fast and 65 cents too high. Now one player call in six is left out and all pitches are times 0.9634.
- Soundtrack player: 16 tunes. 15 share one note table, but 10 slide tables and one vibrato table are separate. One tune is recorded register data, 792 frames, whose pitch bytes are corrected one by one.
- The clock and the raster bar follow the music: the clock counts real seconds, the bar shows a short delay instead of vanishing on frames without music.
- Note: only the note table; its tune has vibrato but no slides. The frame counter that times the picture fades is paused with the music, so it shows at PAL speed.
- Checked offline against the original: the whole soundtrack (about 45,000 player calls) and 12,000 calls of the note. All registers other than pitch are identical. Note: at most 5 cents off. Soundtrack: median 0.1-0.5 cents, 2 in the second-last tune, whose falling sweep ends up to a tone or two off because slide steps are small whole numbers.
- Missed at first: the vibrato table of the second tune (found by listing what was still off), and the recorded tune (the offline player had not set its pointers, so only 9 notes were compared).
- Not touched: picture editor and its two pictures.
- Checked in VICE, started from the disk by name: both programs on ntsc and newntsc next to PAL, and the whole soundtrack once on ntsc: 878 s, PAL 873 s, all 16 tunes in order. The NTSC checker finds nothing more in either. **Not tested on real hardware.**

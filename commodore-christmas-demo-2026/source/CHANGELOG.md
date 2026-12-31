# Change log

Newest first. All versions are unofficial NTSC fixes of the original disk (SHA-1 `386ca0420beab04149b0ab11f814dc5c5e93b1fe`), which was never changed. Details are in [README.md](README.md); pictures and sound for write-ups are in `writeup-material/`.

## Looked at again, nothing changed (2026-12-30)
A viewer who knows the demo wrote that version 5 or an earlier one (not named) runs fine except for the intro, the scrolling greetings and rare one-frame flickers. Measured next to PAL, for learning only; version 5 stays the last version.

- *Logo sliding in:* PAL moves it in every frame, version 5 in every second one, in steps twice as large. In the first frame of each step single lines are wrong, one line higher each time (`writeup-material/logo-slide-PAL-top-v5-two-frames-below.png`). Likely cause: the work no longer fits below the picture and is still running when the next one is drawn.
- *Scrolling greetings:* no glitches in 60 frames in a row, but the fastest rows move about 38 pixels a second instead of 75. That was a deliberate compromise.
- *Outlined snowflakes:* 27 seconds instead of 13, because each drawing step takes twice as many frames. Why isn't known.
- *Details and ideas:* [TODO.md](TODO.md).
- *"Wishes":* no flicker in the 60 frames looked at. The rare jump listed in the README is still the likely one.

## Version 5 (2026-12-26)
`Commodore_Christmas_Demo_2026_NTSC_v5.d64`, SHA-1 `341c01fc9579a24249579f3cde49131f368460f8`

- **Fixed: loud buzz under the speech at the end** ("a Commodore 64"). In every second frame, 25 samples were 43 cycles early or late, because NTSC has an odd number of lines. Now 131 samples in every frame, evenly spaced.
- *Noticed by:* the user, by ear, in the Denise emulator. The question was whether the PAL original buzzes too. It doesn't: its 19,200 samples are exactly 126 cycles apart.
- *Whose fault:* mine. My version 1 fix got the speed right, and nobody had measured the spacing.
- *Didn't work at first:* choosing the short path one line later. It evened out one of the three voices and pushed the other two into the pause.
- *Numbers:* 4 new bytes and 13 changed ones. Buzz near 2 kHz about 13 dB weaker. About 7,838 samples a second (PAL 7,819).
- *Tested:* VICE, both 65-cycle models, start to credits. Later played by the user on a real vintage NTSC C64: "for all I can tell flawless".

## Version 4 (2026-12-26)
`Commodore_Christmas_Demo_2026_NTSC_v4.d64`, SHA-1 `41f8aa3869c49ad18780e8a277a008190ba8cdfc`

- **Fixed: flicker at the end of the first sleigh ride.** The closing picture skipped steps (5 bytes).
- **Fixed: broken fade from the tree room after the 3D maze.** Its interrupt was on line 309. The music also stopped for 21 frames.
- **Fixed: screen flashing blue and black while black bars rise.** Caused by my own earlier helper.
- **Fixed: one-frame flashes while the gift box appears.**
- **Not a fault:** the cut-off look of the "S" in PRESENTS is the font, on PAL too.
- *Noticed by:* the user saw the first two, in Denise. Stepping through the other scene changes next to PAL turned up the other two.
- *Went wrong on the way:* the patch table grew 13 bytes into live code, and the demo stopped two scenes later. The build now checks for that.
- *Lesson:* the music gap in the tree room had been logged before and passed as "same as the last version". Compare with PAL, not with yourself.
- *Tested:* VICE, both models; looks good in Denise, apart from the buzz fixed in version 5.

## Version 3 (2026-12-26)
`Commodore_Christmas_Demo_2026_NTSC_v3.d64`, SHA-1 `d5b9f8553c97d2847d807f485d8d07b97ee41fe3`

- **Fixed: drifting Commodore logo cut off at the side borders.**
- **Fixed: stacked letters of "Presents" at the left edge** while "Proudly" flies in.
- **Fixed: pitch and speed of the short opening tune.**
- *Noticed by:* the new NTSC checker, run on a version I had called finished.
- *Tested:* VICE, both models.

## Version 2 (2026-12-23)
`Commodore_Christmas_Demo_2026_NTSC_v2.d64`, SHA-1 `3ac2d9955b65993646fcad493e22e354cd8a2428`

- **Music at its original pitch and speed.** It had been 20% fast and 65 cents sharp.
- **Fixed: the polygon tree could vanish,** an old race that the new music timing exposed.
- **For NTSC only from here on.**
- *Tested:* VICE, an Ultimate 64 in NTSC mode ("much better", "still a hair off") and a real 1980s NTSC C64 (even better than on the Ultimate 64).

## Version 1 (2026-12-22)
`Commodore_Christmas_Demo_2026_NTSC-wip7.d64`, SHA-1 `766f4c0c8d6bc8f498750a24909b5d574b06ba9c`

- **First version that runs from start to credits on NTSC.** The original stops before its first picture.
- *Noticed by the user on the way:* the flickering 3D maze, and a polygon Christmas tree that was missing altogether.

## Still open
- Versions 3 to 5 on an Ultimate 64.

## In `writeup-material/`
Each picture shows consecutive moments from left to right, broken above, fixed below.

| File | Shows |
|---|---|
| `sleigh-end-...png`, `treeroom-...png`, `stripes-...png`, `giftbox-...png` | The four scene changes of version 4 |
| `..._speech_PAL-v4-v5.wav` | The speech three times: PAL, version 4 (buzz), version 5 |
| `checker-report-v4.html` | What the NTSC checker says about version 4 |

A line from the user, for a future post: "the christmas demo is the gift that keep giving".

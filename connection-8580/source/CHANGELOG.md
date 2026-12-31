# Changelog

## Version 2 (2026-12-26)

SHA-1 `24cb96bb5233a7e6bdfe92a2f3b9b5121f05b9b1`.

- Noticed by the human tester: in the first ten seconds three vertical bars flicker above the rider on the right, then vanish. Not on PAL. Picture: `writeup-material/v1-bars-above-rider.png`.
- Cause: every eighth frame the program shifts the cloud rows by one character. It also shifts row 25, which isn't visible but holds the sprite pointers. PAL finishes before the top stars are set up. NTSC finishes 54 lines into the next frame, so the last star got a character code as its picture. Which one depended on the clouds, so it was mostly invisible.
- Fix: one byte at `$09FD` (STA becomes LDA).
- Why it was missed: only 1 frame in 8 is affected, and the frame-by-frame look started 20 seconds in.
- The sound sample was silent: it was cut from the 32 seconds before the music starts, and only its length had been checked. Replaced.
- The human tester's verdict on version 2: "the demo seems to work flawlessly now" (machine or emulator not noted). Later, on a real vintage NTSC C64: "100% as best as I can tell short of running two machines side by side".
- Tests repeated: about 21,190 frames on each NTSC model without a missed split, music as in version 1, PAL program unchanged.

## Version 1 (2026-12-26)

SHA-1 `b84d9cb49cc9f0b628901bb68774d0fe869ab0ee`. First NTSC version; see README.md for the changes.

How it went, for later write-ups:

- First fix started with `ntsc_check.py`. In 18 seconds it named the three things that mattered: the PAL-length timer at `$08A6`, the unsteady color split at `$08EB` and the PAL tuning.
- Its top finding was wrong: "stops at 166 seconds". The demo never stops. Some rarely used code in the music player simply hadn't run yet on NTSC. The checker now compares what is still running before it says so, and has a test for it.
- The first build rounded the notes down, up to 9.5 cents off in the lowest octave. Now rounded to nearest, at most 6 cents.
- The tune comparison then showed eight single drum hits 6,282 cents off (a low thump had become a high blip for 1/50 second). Cause: notes past the end of the table. An average alone (99.92% within 5 cents) would have hidden it.
- The comparison needed one more undocumented opcode (`ARR`) in the skill's 6502 core.

Open: test on an Ultimate 64.

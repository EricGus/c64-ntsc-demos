# Seasons Greetings from A Commodore: unofficial NTSC fix

A tribute to Commodore's 1982 Christmas demo: about nine minutes of scenes on one disk side, then it starts again. The original is for PAL and stops on NTSC machines. This version runs all of it, including the restart, with the music at its original pitch and speed.

The original is by majdnemkocka (idea and supervision) and Claude Opus 5.6 (code, graphics, music): https://github.com/majdnemkocka/seasons-greetings-from-a-commodore

The adaptation was done by an AI, Claude, with a human testing the result. It is unofficial: the author of the original wasn't involved, and all credit for the demo goes to them.

- **This disk is for NTSC only.** On PAL, use the original. Both are built from the same source with a switch, and the NTSC changes leave the PAL build exactly as it was.
- **Tested:** VICE (6567R8 and 8562), two full passes. Every scene up to the snowman was also tested on a real NTSC C64, and the human tester approved the complete disk.
- **NTSC models:** the oldest NTSC machines (6567R56A) aren't supported.
- **Drive:** a real 1541 or an accurate emulation of one (Ultimate, Pi1541, VICE). SD2IEC probably won't work, as with the original.
- **Known differences:** movement pauses in every sixth picture to keep the PAL speed. The effects on the monitor in the commercial aren't at exactly the same point as on PAL. In the opening, the bells and wind are slightly less even.

Licenses: MIT for the demo (`LICENSE`), BSD 3-Clause for the Bitfire loader (`LICENSE-bitfire`).

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `88955ef0da49d4029b40cf06de3c7daa52d4055d` | seasons-greetings.d64 (original) |
| `e6eb97a9b8b0c4d6c069104ebba2420ccc2be787` | SeasonsGreetings_NTSC_v1.0.d64 (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

# Commodore Christmas Demo 2026: unofficial NTSC fix

![Commodore Christmas Demo 2026, now in NTSC](title.png)

A Commodore 64 demo by Censor Design and friends. The original stops before its first scene on NTSC machines. This version plays through to the end of the credits, with the music at its original pitch and speed.

The patching was done by an AI, Claude, with a human testing the result. It is unofficial: the authors of the original weren't involved, and all credit for the program goes to them.

- **Tested:** VICE (6567R8 and 8562) from start to end. Version 2 also ran well on an Ultimate 64 in NTSC mode and on a real 1980s NTSC C64. Version 4 also looks good in the Denise emulator. Version 5 ran flawlessly on a real vintage NTSC C64, as far as the tester could tell. Versions 3 to 5 haven't been tried on the Ultimate 64 yet.
- **For NTSC only:** use the original on PAL. The oldest NTSC machines (6567R56A) aren't supported.
- **Known differences:** it takes about 12 seconds longer to start, and stays on the last picture instead of starting over.

**New in version 5:** the loud buzz under the spoken words at the end is gone.

**New in version 4:** four scene changes are clean now: the end of the sleigh ride (flicker), the way out of the tree room (broken picture, and the music stopped for a moment), the black bars rising on blue (flashing) and the gift box appearing (flashing).

**New in version 3:** the drifting Commodore logo is no longer cut off at the sides, the letters of "Presents" no longer show at the left edge while "Proudly" flies in, and the short opening tune has its original pitch and speed.

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `386ca0420beab04149b0ab11f814dc5c5e93b1fe` | Commodore_Christmas_Demo_2026.d64 (original) |
| `341c01fc9579a24249579f3cde49131f368460f8` | Commodore_Christmas_Demo_2026_NTSC_v5.d64 (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

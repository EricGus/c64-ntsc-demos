# State of the AI: unofficial NTSC fix

A Commodore 64 demo; its title page credits Statler, Mahna Mahna and "AI-native development with Claude". The original stops at a black screen on NTSC machines. This version runs, with the music at its original pitch and speed.

The patching was done by an AI, Claude, with a human testing the result. It is unofficial: the authors of the original weren't involved, and all credit for the program goes to them.

- **Tested:** VICE (6567R8, 8562 and the old 6567R56A) and an Ultimate 64 in NTSC mode. It also runs well on a real 1980s NTSC C64.
- **PAL:** still runs there, unchanged.
- **Warning:** the demo flashes a lot.

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `4e2a5eb1d0f87c4d111d39299651bc48fb265c4f` | state_of_the_ai.prg (original) |
| `fe4428a9ef41d0a84bf383cc4d5792c3fec7cf61` | state_of_the_ai_NTSC_v2.prg (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

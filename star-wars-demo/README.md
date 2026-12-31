# Star Wars Demo: unofficial NTSC fix

![Star Wars Demo, now in NTSC](title.png)

A two-disk Commodore 64 demo by Censor Design. The original breaks down early on NTSC machines. This version plays through both disks, with the music retuned. Start disk 1, and change to disk 2 when it says "flip disk". The original comes as a zip with both disks; patch both.

The patching was done by an AI, Claude, with a human testing the result. It is unofficial: the authors of the original weren't involved, and all credit for the program goes to them.

- **Tested:** VICE (6567R8 and 8562) and an Ultimate 64 in NTSC mode. It also runs well on a real 1980s NTSC C64.
- **For NTSC only:** use the original on PAL. The oldest NTSC machines (6567R56A) aren't supported.
- **Known differences:** all music is at its original pitch; a few pieces still play a little fast, to fit their scenes.

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `2b7f956a6f369c0dc69737982c37671ffc7706b8` | starwars_s1.d64 (original) |
| `6411e198277c3a3571a350065b1c6ac699645f1c` | starwars_s1_NTSC_v2.d64 (fixed) |
| `601c7ebb5f113203fb64978e06a1bfd959576123` | starwars_s2.d64 (original) |
| `b321899e2153a22e0685501bb4befdc89e04a812` | starwars_s2_NTSC_v2.d64 (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

# Connection (8580 version): unofficial NTSC fix

![Connection (8580 version), now in NTSC](title.png)

A one-screen Commodore 64 demo: three riders on a rainbow, with music. On NTSC machines the original's riders vanish and the picture breaks up. This version shows it properly, with the music at its original pitch and speed.

The patching was done by an AI, Claude, with a human testing the result. It is unofficial: the authors of the original weren't involved, and all credit for the program goes to them.

- **Tested:** VICE (6567R8 and 8562) and a real vintage NTSC C64.
- **NTSC models:** the oldest NTSC machines (6567R56A) aren't supported.
- **Known differences:** the clouds and the moving stars are about 20% faster than on PAL.

**New in version 2:** the three bars that flickered above the right-hand rider near the start are gone.

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `fa60778d413566174b6a5d94ea528ede17e60bb6` | connection-8580.prg (original) |
| `24cb96bb5233a7e6bdfe92a2f3b9b5121f05b9b1` | connection-8580_NTSC_v2.prg (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

# Midnight Splashdown: unofficial NTSC fix

A Commodore 64 demo by @chrzx74. The original freezes on NTSC machines as soon as you leave the title screen. This version runs. Press D for the demo or T to type letters yourself.

The patching was done by an AI, Claude, with a human testing the result. It is unofficial: the author of the original wasn't involved, and all credit for the program goes to them.

- **Tested:** VICE (6567R8 and 8562). Not yet tested on real hardware.
- **For NTSC only:** use the original on PAL. The oldest NTSC machines (6567R56A) aren't supported.
- **Known differences:** the scroller runs about 20% faster than on PAL. The jingles play at their original pitch and speed.

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `cda4911c5fca51e644ee4d92d24f1904a3882e7a` | Midnight Splashdown.prg (original) |
| `1d8288f5ba20b5b50a4ac7edf6a01c4a2748bad3` | Midnight_Splashdown_NTSC.prg (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

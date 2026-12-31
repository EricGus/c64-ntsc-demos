# Robot Brothers: unofficial NTSC fix

A one-file Commodore 64 demo: two talking robot heads, with music and digitized speech. On NTSC machines the original runs, but the faces turn into garbage for moments while the robots talk, phrases are cut short, and the music plays too fast and too high. This version fixes all of that.

**It is one file for both kinds of machine:** it checks the computer at the start, and on PAL it runs the original unchanged.

The patching was done by an AI, Claude, with a human testing the result. It is unofficial: the authors of the original weren't involved, and all credit for the program goes to them.

- **Tested:** VICE (6567R8, 8562 and PAL), and confirmed by the human tester.
- **NTSC models:** the oldest NTSC machines (6567R56A) aren't supported.
- **Known differences:** none that we could see. In a few single frames the text on the foreheads moves one pixel a frame early.

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `b46749f67a11a629afbd1c4881ac553bebe97c93` | robot-brothers.prg (original) |
| `ceeb1bafe2abf7488dedf6dbf6c4d6d82e9fa9e1` | robot-brothers_NTSC_v1.0.prg (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

# Edge of Disgrace: unofficial NTSC fix

![Edge of Disgrace, now in NTSC](title.png)

A three-disk Commodore 64 demo by Booze Design (2008). On NTSC machines the original stops with a black screen while loading. This version plays all three disks from the opening to the closing picture, with the music at its original pitch and speed.

The patching was done by an AI, Claude, with a human testing the result. It is unofficial: the authors of the original weren't involved, and all credit for the demo goes to them.

## How to play it

1. Start **disk 0** with `LOAD"*",8,1` and `RUN`.
2. When it asks for it, put in **disk 1, side A** (`1a`).
3. When FLIP DISK blinks under the closed eye, put in **side B** (`1b`).

Both sides of disk 1 also start on their own, but then you miss the opening. Use the three fixed disks together, don't mix them with the originals. The original comes as a zip with three disks; patch all three.

- **Tested:** all three disks in one go on a real NTSC C64. Also in VICE (6567R8 and 8562) and at different drive speeds. Not tried on an Ultimate 64.
- **For NTSC only:** use the original on PAL. The oldest NTSC machines (6567R56A) aren't supported.
- **Known differences:** some effects are less tall than on PAL, and a few busy ones show fewer pictures a second at the right speed. FLIP DISK stands below the picture instead of around it. The picture editor on disk 0 isn't changed.

`WRITE-UP.md` tells how it was done.

**Version 1.0** is the first release.

## Get the fixed version

The finished files are in `ready-to-run/`. Or patch your own copy of the original:

- **Any computer:** open `patch.html` in a browser and drop the original on the page. It works offline.
- **Windows 10 or 11:** drag the original onto `patch.bat`.
- **macOS or Linux:** `sh patch.sh ORIGINAL`

If the original came in a zip, unpack it first. The patcher compares your file's SHA-1 with the one below and stops if it differs. It never changes the original, and it checks the result before saving it. Files in `patches/` also work with other BPS patching tools.

## Checksums (SHA-1)

| File | |
|---|---|
| `71f0e6b0c9642e922c89bee68f9e6a3eb12a3437` | EdgeOfDisgrace_0.d64 (original) |
| `8946e69fa3ac1dc4785313c8a2519e38ac3d8399` | EdgeOfDisgrace_0_NTSC_v1.0.d64 (fixed) |
| `3e94e4f72c96cc8fbe2ba33aec849ce11693067f` | EdgeOfDisgrace_1a.d64 (original) |
| `ed3975fa817b1d849c133193d51bbfccc8d8203a` | EdgeOfDisgrace_1a_NTSC_v1.0.d64 (fixed) |
| `f191d7fe7bc8aaf0b06a028a001edeb88aec900f` | EdgeOfDisgrace_1b.d64 (original) |
| `beeb488c19b7467fde675fbb8bf6f8f386a21f61` | EdgeOfDisgrace_1b_NTSC_v1.0.d64 (fixed) |

The same program can exist as slightly different disk images, for example after somebody saved to the disk. If yours doesn't match, look for another copy.

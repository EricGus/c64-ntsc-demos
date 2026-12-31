# To do: what could still be better

Version 1.0 is the current version, one file for PAL and NTSC. Confirmed by the human tester (machine not named). No visible fault is known.

Checked again on 2026-12-30 with the improved `ntsc_check.py` (VICE 3.10, model `ntsc`), next to the original. **Known** means measured or seen, **idea** means untested. Times count from power-on.

| | What | Worth it? |
|---|---|---|
| 1 | Two short music gaps in four minutes | Low: listen first |
| 2 | Text on the foreheads moves one frame early | No |

## 1. The music gaps

**Known.** At 55.8 and 209.8 s, three frames instead of two pass between two music calls. PAL has no gap there. In both cases an extra frame seems to be followed directly by another one.

**Idea.** In `fix.asm` the extra frame is taken early when a face isn't finished, and the credit counter may go negative. Check whether a second one can follow at once, and if so, whether it can wait one step.

## 2. The foreheads

**Known.** In 9 of 305 compared steps the text on the foreheads is one pixel ahead, always during speech. All other steps are identical to PAL, pixel for pixel.

## Other gaps

- Tested on PAL in VICE only, not on a real PAL C64.
- `build.py` needs `unpacked.bin`, a memory dump made with VICE. A script that unpacks the original by itself would make the build simpler.
- **The oldest NTSC machines** (6567R56A, 64 cycles per line) aren't supported.
- **`patch.bat`** in the release package has never been tried on Windows.

## Before a new version goes out

Compare with PAL again on both NTSC models (`ntsc` and `newntsc`), run it on PAL and compare it with the original there, and try it on a real C64. The original stays untouched; its SHA-1 is in the README of the release. Then update the change log and take the item off this list.

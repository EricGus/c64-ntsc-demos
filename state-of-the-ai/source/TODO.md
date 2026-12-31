# To do: what could still be better

Version 2 is the current version, one file for PAL and NTSC. It runs on a real NTSC C64 and on an Ultimate 64. The scanner finds nothing in 240 seconds, about four loops.

Checked again on 2026-12-30 with the improved `ntsc_check.py` (VICE 3.10, model `ntsc`), next to the original. **Known** means measured or seen, **idea** means untested. Times count from power-on.

No fault is known. What is left are gaps in the tests:

| | What | Worth it? |
|---|---|---|
| 1 | Version 2 on the oldest NTSC machines | If somebody has one |
| 2 | A real PAL C64 | If somebody has one |

## 1. The oldest NTSC machines

**Known.** Version 1 ran on the 6567R56A (64 cycles per line) in VICE, the only one of our fixes that does. For version 2 this wasn't written down, and pitch and speed were worked out for the later chips.

## 2. PAL

**Known.** On PAL the file starts the original unchanged, checked in VICE. The original shows a split flash there when a beat falls on a pattern change (about line 112). That is a fault of the original and was left alone on purpose. The NTSC version has a fix for it, which could be used on PAL as well.

## A note for everybody

The demo flashes a lot. The epilepsy warning on its title page is meant seriously.

## Other gaps

- `patch.bat` in the release package has never been tried on Windows.

## Before a new version goes out

Compare with PAL again on both NTSC models (`ntsc` and `newntsc`), and try it on a real C64. The original stays untouched; its SHA-1 is in the README of the release. Then update the change log and take the item off this list.

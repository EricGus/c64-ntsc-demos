# To do: what could still be better

Version 2 is the current version. It runs on a real NTSC C64 without a visible fault, and the scanner finds nothing in 200 seconds.

Checked again on 2026-12-30 with the improved `ntsc_check.py` (VICE 3.10, model `ntsc`), next to the original. **Known** means measured or seen, **idea** means untested. Times count from power-on.

| | What | Worth it? |
|---|---|---|
| 1 | Clouds and moving stars run 20% faster | Maybe: easy to try |
| 2 | Pulse-width sweeps 4% smaller | No: hard to hear |
| 3 | One drum hit 65 cents sharp | No: hard to hear |

## 1. Clouds and stars

**Known.** They move once per frame, so 60 times a second instead of 50. Riders and wheels are already corrected.

**Idea.** The music already leaves out every sixth call; the same counter could hold clouds and stars still in that frame. The cloud scroll is the tightest spot of the program (done by line 54, must be done before 56), so add nothing to it on the way; skip the whole call instead.

## 2 and 3. The sound

- The player reads the speed of its pulse sweeps from the note table, which is now 4% lower. Median difference 5 of 4,096 steps. A separate table would fix it.
- One drum hit (16 Hz) shares a byte with another one, so only one of the two can be right.

## Other gaps

- Not tried on an Ultimate 64.
- **The oldest NTSC machines** (6567R56A, 64 cycles per line) aren't supported.
- **`patch.bat`** in the release package has never been tried on Windows.

## Before a new version goes out

Compare with PAL again on both NTSC models (`ntsc` and `newntsc`), and try it on a real C64. The original stays untouched; its SHA-1 is in the README of the release. Then update the change log and take the item off this list.

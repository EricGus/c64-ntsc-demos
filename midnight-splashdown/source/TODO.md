# To do: what could still be better

The current version works in VICE. It has not been confirmed on real hardware yet.

Checked again on 2026-12-30 with the improved `ntsc_check.py` (VICE 3.10, model `ntsc`), next to the original. **Known** means measured or seen, **idea** means untested. Times count from power-on.

| | What | Worth it? |
|---|---|---|
| 1 | Test on a real NTSC C64 or Ultimate 64, and listen | Yes, first of all |
| 2 | Everything runs 20% faster | Only if somebody minds |
| 3 | Diver, waves and letters move a little less often | Low |

## 1. Real hardware

Never done, nor has anyone listened to the sound. Worth looking at: the pattern in the lower border, which runs on into the first lines of the next frame, and the author's signature there.

## 2. The speed

**Known.** The picture moves once per frame, so the scroller runs about 20% faster and one loop takes 77 seconds instead of 92. The scanner reports the sound player at 60 calls a second for the same reason (`$1F73`). The jingles themselves have PAL's pitch and length.

**Idea.** Leave out every sixth step of the scroller and of the movement, as most of our other fixes do. The frame is very full, so the counter has to go where a few cycles are left: line 184 is the calmest place.

## 3. Movement

**Known.** Diver, waves and falling letters are updated about 21 times a second, 23 to 24 on PAL.

## How to measure

The title waits for a key:

```bash
ntsc_check.py FIXED.prg --pal ORIGINAL.prg --seconds 150 --press D@25
```

`T@25` starts the typing mode instead. No other findings in either mode.

## Other gaps

- **The oldest NTSC machines** (6567R56A, 64 cycles per line) aren't supported.
- **`patch.bat`** in the release package has never been tried on Windows.

## Before a new version goes out

Compare with PAL again on both NTSC models (`ntsc` and `newntsc`), in both modes, and try it on a real C64. The original stays untouched; its SHA-1 is in the README of the release. Then update the change log and take the item off this list.

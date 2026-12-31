# To do: what could still be better

Version 2 is the current version. It was played on an Ultimate 64 with a 1702, and version 1 on a real NTSC C64. Nothing here is a crash.

Checked again on 2026-12-30 with the improved `ntsc_check.py` (VICE 3.10, model `ntsc`), next to the original. **Known** means measured or seen, **idea** means untested. Times count from power-on.

| | What | Where | Worth it? |
|---|---|---|---|
| 1 | A few harsh notes | disk 2, start of the end credits | Yes: heard by the tester |
| 2 | Stray lines or specks for one frame | disk 1, silhouettes and trooper exit | Yes |
| 3 | Scenes run at NTSC speed, music at PAL speed | whole demo | A big change |
| 4 | Darth Vader's TIE fighter scene lasts longer | disk 1, 133 s | Low |
| 5 | A rising sound ends 50 cents too high | disk 2, start of the tune after the cantina | Low |

## 1. The harsh notes

**Known.** Heard on an Ultimate 64 in version 2, right at the start of the end credits (tune 2/25). Never looked into.

**Idea.** Record all sound registers there on PAL and NTSC and compare them call by call (`sidcmp.py` in the skill). Likely suspects: a music call that is interrupted halfway, a slide with a small step, or an ending that is cut when the tune starts.

## 2. Stray lines

**Known.** Single lines or specks can appear for one frame in the silhouette scene and at the bottom edge of the trooper exit.

**Idea.** `motion.py` lists lines that look different for one frame only, with the picture number. That gives the exact frame to look at.

## 3. Speed of the scenes

**Known.** Movement counts frames, so scenes run about 20% fast and tunes are faded a little earlier in the song than on PAL. Two tunes skip fewer calls (1 in 9, 1 in 8) so that their endings fit, and play 5 to 6% fast.

**Idea.** Leave out every sixth step of each scene, too. That means a change in every part of the demo, and it needs new checks of all loads.

## 4. The TIE fighter

**Known.** 16 seconds on NTSC, 10 on PAL (interrupt at `$40A8`). It looks normal; probably it waits for something that comes at a fixed time, such as the disk or the music. Not traced.

## 5. The rising sound

**Known.** A 14-second sweep at the start of 2/8 ends about 50 cents high, because its step is a whole number.

**Idea.** Alternate between two steps.

## Checked, and fine

The scanner has more hints on disk 2: music too fast at 17 s is a short jingle timed to its scene, left alone on purpose, and the music gaps at 284 and 298 s are changes of the tune. An unsteady `$D011` write (`$82F8`, 125 s, up to 9 cycles) hasn't been looked at in the picture.

## Other gaps

- **The oldest NTSC machines** (6567R56A, 64 cycles per line) aren't supported.
- **`patch.bat`** in the release package has never been tried on Windows.

## Before a new version goes out

Compare with PAL again on both NTSC models (`ntsc` and `newntsc`), swap the disks live, and try it on a real C64. The original stays untouched; its SHA-1 is in the README of the release. Then update the change log and take the item off this list.

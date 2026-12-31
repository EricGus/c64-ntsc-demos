# C64 demos, fixed for NTSC

Commodore 64 demos from PAL countries, changed so that they run on NTSC (American) machines, with the music back at its original pitch and speed.

| Demo | Original by | Play it | Version | Tested on |
|---|---|---|---|---|
| [Commodore Christmas Demo 2026](commodore-christmas-demo-2026/) | Censor Design and friends | [disk](commodore-christmas-demo-2026/ready-to-run/) | 5 | VICE, real C64 |
| [Connection (8580)](connection-8580/) | Vision (2023) | [file](connection-8580/ready-to-run/) | 2 | VICE, real C64 |
| [Edge of Disgrace](edge-of-disgrace/) | Booze Design | [3 disks](edge-of-disgrace/ready-to-run/) | 1.0 | VICE, real C64 |
| [Midnight Splashdown](midnight-splashdown/) | @chrzx74 | [file](midnight-splashdown/ready-to-run/) | 1 | VICE only so far |
| [Robot Brothers](robot-brothers/) | not known to us | [file](robot-brothers/ready-to-run/) | 1.0 | VICE, and by our tester |
| [Seasons Greetings from A Commodore](seasons-greetings/) | [majdnemkocka](https://github.com/majdnemkocka/seasons-greetings-from-a-commodore) | [disk](seasons-greetings/ready-to-run/) | 1.0 | VICE, and by our tester (most scenes on a real C64) |
| [Star Wars Demo](star-wars-demo/) | Censor Design | [2 disks](star-wars-demo/ready-to-run/) | 2 | VICE, Ultimate 64, real C64 |
| [State of the AI](state-of-the-ai/) | Statler, Mahna Mahna | [file](state-of-the-ai/ready-to-run/) | 2 | VICE, Ultimate 64, real C64 |

**To download:** open the link under "Play it", click the file, then the download button. For everything at once, use **Code > Download ZIP** at the top of this page.

Fixes get better over time. The newest version is always here, and each demo's change log or notes say what changed.

## What's in each folder

- `ready-to-run/`: the fixed disks or programs.
- `patch.html`, `patch.bat`, `patch.sh`: make the fixed version from your own copy of the original. They check that it's the right file and never change it.
- `README.md`: what was wrong, what still differs from PAL, and checksums.
- `source/`: how it was done: patches, build scripts, notes and pictures. The helper scripts in there are working tools from the job and may need changes to run elsewhere. Some builds need the original, which isn't included.
- `source/TODO.md`: **what could still be better**, with measurements and ideas. Help is welcome.

## Good to know

- These are **unofficial** versions. The authors of the originals weren't involved, and all credit for the demos goes to them. If you are one of them and want something changed or taken down, please open an issue.
- The oldest NTSC machines (6567R56A chip, 1982) are mostly not supported.
- On PAL, use the originals.
- Some of these demos flash a lot.

## Credits

The demos: their original authors, see the table above.

The NTSC versions: made by [EricGus](https://github.com/EricGus) (idea, choice of demos, testing on real hardware) and [Claude](https://github.com/claude), an AI by Anthropic (analysis, code and patches).

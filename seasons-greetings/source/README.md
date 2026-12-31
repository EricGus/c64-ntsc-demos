# Source of the NTSC version

`ntsc-build.patch` holds every change against commit `f001a8d` of https://github.com/majdnemkocka/seasons-greetings-from-a-commodore

    git checkout f001a8d
    git apply ntsc-build.patch
    NTSC=1 BITFIRE=/path/to/bitfire ./build.sh

Needs ACME 0.97 and Bitfire. Without `NTSC=1` the build gives the same PAL disk with and without this patch's NTSC changes (SHA-1 `3e74211fb963484da50f30e14dc761601512a8c9` on our Mac). That disk differs from the published one in a few hundred bytes of picture data, with or without our changes, probably from rounding in the picture scripts. The patch also contains small changes that let the build run on a Mac.

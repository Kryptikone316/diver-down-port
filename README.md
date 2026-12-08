# diver-down-port

Diver Down (Escada Games) on the Datafrog SF3500: launcher, button map, settings text and notices. The engine is the
separate "spine" repository, godot3-sf3500 (Godot 3.5.3 + software 2D renderer + sf3500 platform); this game needs no
engine changes of its own. No game files are in this repository; the player supplies diverDown.pck.

    # in the spine
    ./setup.sh 3.5.3 && SF3500_TC=<toolchain> ./build.sh sf3500
    # here
    SF3500_TC=<toolchain> SPINE=<spine path> ./package.sh

MIT (see LICENSE) for the files here.

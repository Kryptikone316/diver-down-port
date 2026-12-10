# diver-down-port

[Diver Down](https://escada-games.itch.io/diver-down) (Delta-key and Sklaiser, Escada Games, Godot Wild Jam #2) on the
Datafrog SF3500 and the other TreeFrogUI handhelds. An unofficial, fan-made port: it is not made, checked or endorsed by
the game's makers.

**No game files are in this repository or in the package.** The port runs the game's own `diverDown.pck`, which each
player downloads from the game's page (free) and copies to the card. The game file is only read, never changed.

## What this is
The game is a Godot 3.5 project, and the handheld has no GPU, so the port is Godot 3.5.3-stable itself, built for the
device with a software 2D renderer and an `sf3500` platform (display, sound and pad through the device's own drivers).
That engine work is the separate **spine** repository, [godot3-sf3500-spine](https://github.com/Kryptikone316/godot3-sf3500-spine)
(a software 2D renderer and the `sf3500` platform for Godot 3; the same code the Pocket Tactics port uses), pulled in here as
`spine/`. The rest of this repository is specific to Diver Down:

- `overlay/drivers/sw/sw_screen_effects.cpp`: the dive ripple, a CPU version of the game's screen-reading shader.
- `package-src/`: launcher script (`run.sh`), button map (`keymap.ini`), settings screen text (`game.ini`), the on-screen
  hint replacements (`text.ini`), engine-side fixes that leave the game file alone (`nodes.ini`, `medium.ini`, `light.ini`,
  `shadow.gd`), notices, licences, box art.
- `package.sh`: stages the package (framework only, it refuses to include a `.pck`). `build.sh`: builds the engine and calls it.

## Build
    git clone --recurse-submodules https://github.com/Kryptikone316/diver-down-port
    SF3500_TC=<Codescape MIPS toolchain root> PYTHON=<python3 with SCons> ./build.sh

Needs the MIPS toolchain used for the other ports (`bin/mips-mti-linux-gnu-gcc`, glibc 2.20 sysroot). The Godot source is
downloaded from the official 3.5.3-stable release (or give `GODOT_TARBALL`). The result is `package/diverdown/`.

## Use
Copy `diverDown.pck` (from the Linux download, version 1.1 or later) into `roms/ports/diverdown/gamedata/`. Controls: D-pad
moves and aims, A or X jump, B or Y dive, START pause, SELECT restart the stage, L1+R1 mute, SELECT+START leave.
A settings screen before the game offers Effects (Full, Medium, Light: fewer splash drops for speed) and Sound.
See `package-src/README.txt`.

## Licence
MIT for the files here (`package-src/LICENSE`). Godot is MIT; its notices are in `package-src/licenses` and in the package.
See `package-src/NOTICE.md` for the notices and for what is not included.

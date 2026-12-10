# Diver Down runner (SF3500) - notices

This package contains no part of the game Diver Down. It runs the game file you provide yourself.

## What is in here
- `diverdown.mipsel`: the Godot Engine 3.5.3 (stable) with two additions for the Datafrog SF3500:
  a software 2D renderer (`drivers/sw/`) and a platform layer (`platform/sf3500/`). Godot is MIT licensed
  (Copyright (c) 2007-2022 Juan Linietsky, Ariel Manzur; Copyright (c) 2014-2022 Godot Engine contributors);
  its licence and third-party notices (FreeType, libpng, libwebp, zlib, PCRE2, stb_vorbis, and others) are in `licenses/`.
- The platform layer's display, sound and pad glue is derived from TreeFrogUI's SF3000 patches, distributed under
  GPL-compatible terms.
- The additions by AthruZ (Kryptikone316) are under the MIT licence (`licenses/Port-LICENSE.txt`), with one exception: the
  dive ripple (`drivers/sw/sw_screen_effects.cpp`) follows the maths of the game's own GPL-2.0 shader and is offered under the
  GNU GPL version 2 (`licenses/GPL-2.0.txt`). The complete source of `diverdown.mipsel` is public (see the source link in
  the setup guide), so the binary can be rebuilt and checked.
- The settings screen uses the 8x8 bitmap font `font8x8_basic` by Daniel Hepper, public domain (`licenses/font8x8.txt`).
- Box art `boxart.png` is fan-made artwork that uses no game assets.

## Not in here
Diver Down was made by Delta-key (code, design, music, sound) and Sklaiser (sprites), published by Escada Games. The
tileset is by Adam Saltsman (public domain). The source code is on GitHub under GPL-2.0, but the repository has the scenes
and scripts, not the finished sprites, music or sound effects, and the game download states no licence for those, so the game is not distributed with this port; download it
from its authors' page. This is an unofficial, fan-made port.

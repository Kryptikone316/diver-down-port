#!/bin/bash
# Stage the framework-only package (no game data) in package/: "Diver Down.sh" + diverdown/
# usage: ./package.sh   (after building the spine: SPINE=path to godot3-sf3500, SF3500_TC as for the build)
set -e
cd "$(dirname "$0")"
: "${SF3500_TC:?set SF3500_TC to the toolchain root}"
SPINE=${SPINE:-../godot3-sf3500}
OUT=$PWD/package
BIN=${BIN:-$SPINE/godot/bin/godot_sf3500.sf3500.opt.mips}
rm -rf "${OUT:?}/diverdown" "${OUT:?}/Diver Down.sh"
mkdir -p "$OUT/diverdown/gamedata" "$OUT/diverdown/licenses"
"$SF3500_TC/bin/mips-mti-linux-gnu-strip" -o "$OUT/diverdown/diverdown.mipsel" "$BIN"
cp package-src/run.sh "$OUT/diverdown/run.sh"; chmod +x "$OUT/diverdown/run.sh"
cp package-src/game.ini package-src/keymap.ini package-src/README.txt package-src/NOTICE.md "$OUT/diverdown/"
for f in package-src/boxart.png package-src/diverdown-help.png; do [ ! -f "$f" ] || cp "$f" "$OUT/diverdown/"; done
cp package-src/gamedata-README.txt "$OUT/diverdown/gamedata/README.txt"
cp "$SPINE/godot/LICENSE.txt" "$OUT/diverdown/licenses/Godot-LICENSE.txt"
cp "$SPINE/godot/COPYRIGHT.txt" "$OUT/diverdown/licenses/Godot-COPYRIGHT.txt"
cp package-src/LICENSE "$OUT/diverdown/licenses/Port-LICENSE.txt"
cp package-src/licenses/font8x8.txt "$OUT/diverdown/licenses/font8x8.txt"
printf '#!/bin/sh\nset -eu\nexec /mnt/sdcard/roms/ports/diverdown/run.sh "$@"\n' > "$OUT/Diver Down.sh"
chmod +x "$OUT/Diver Down.sh"
# the package must never hold game data
if find "$OUT" \( -name '*.pck' -o -name '*.x86_64' \) | grep -q .; then echo "game data found in the package" >&2; exit 1; fi
ls -la "$OUT/diverdown"

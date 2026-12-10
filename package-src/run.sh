#!/bin/sh
set -u

PORT_DIR=/mnt/sdcard/roms/ports/diverdown
cd "$PORT_DIR"
rm -f /mnt/sdcard/cubegm/port_error.txt
export LD_LIBRARY_PATH=/mnt/sdcard/cubegm/lib:/mnt/sdcard/cubegm/usr/lib:${LD_LIBRARY_PATH:-}

# The game data is NOT part of this port. Put the game's own diverDown.pck (version 1.1 or later, from the Linux
# download on https://escada-games.itch.io/diver-down) in gamedata/ (see README.txt).
PCK=
for f in "$PORT_DIR/gamedata/diverDown.pck" "$PORT_DIR/diverDown.pck"; do
    if [ -f "$f" ]; then PCK=$f; break; fi
done
if [ -z "$PCK" ]; then
    # same "game data missing" help screen the other ports use
    if [ -x /mnt/sdcard/cubegm/port_check.sh ]; then
        /mnt/sdcard/cubegm/port_check.sh diverdown \
            https://escada-games.itch.io/diver-down \
            /mnt/sdcard/frogui/port-help/diverdown.png \
            "$PORT_DIR/gamedata" diverDown.pck
    fi
    echo "Diver Down: game data (diverDown.pck) not found in $PORT_DIR/gamedata" > log.txt
    exit 0
fi

# Sound is chosen on the settings screen the program shows before the game starts; it is kept in settings.ini next to
# this script. game.ini (screen text, frame size) and keymap.ini (button layout) are read from here too.

mkdir -p "$PORT_DIR/save"
export XDG_DATA_HOME="$PORT_DIR/save"
export XDG_CONFIG_HOME="$PORT_DIR/save"
export HOME="$PORT_DIR/save"

# Diagnostics are off unless a file named "debug" is in this folder: then the log gets frame timing, memory and a
# profile of where the time goes, and is pushed to the card every second so that it survives a lock-up of the device.
SYNCER=
if [ -f "$PORT_DIR/debug" ]; then
    export PT_MEMLOG=1
    export PT_PROFILE=1
    ( while :; do sync; sleep 1; done ) &
    SYNCER=$!
fi

# Output goes to log.txt in the port folder, with an exit code line.
[ -f log.txt ] && cp log.txt log.prev.txt
: > log.txt
rc=0
"$PORT_DIR/diverdown.mipsel" --main-pack "$PCK" < /dev/null >> log.txt 2>&1 || rc=$?
echo "EXIT CODE: $rc" >> log.txt
[ -n "$SYNCER" ] && kill "$SYNCER" 2>/dev/null
sync
exit "$rc"

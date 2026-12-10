Diver Down - runner for the Datafrog SF3500
===========================================

Diver Down is a stealth platformer by Delta-key and Sklaiser (Escada Games), made for Godot Wild Jam #2:
https://escada-games.itch.io/diver-down   Source: https://github.com/Escada-Games/diver_down

This port contains NO game data. It is only the engine side: a build of the open source Godot 3.5.3
engine for this handheld (no GPU here, so it draws in software), plus the launcher. You supply the game:

1. Download the Linux version from the itch.io page above (free).
2. Copy diverDown.pck out of it into  roms/ports/diverdown/gamedata/  on the card.
3. Start "Diver Down" from the Ports list.

Use the current version (1.1 or later). The original jam build does not run on this engine.

Controls
  D-pad            move and aim
  A or X           jump
  B or Y           dive (hold a direction towards a wall, floor or ceiling)
  START            pause
  SELECT           restart the stage
  L1 + R1          mute
  SELECT + START   leave the game at once

The game's hints on screen name these buttons (the desktop game names keyboard keys). Your game file is not changed;
the replacement lines are in text.ini. The button layout can be changed in keymap.ini; if you move jump, dive or mute,
adjust text.ini to match.

Settings screen
  Before the game starts a small screen offers Start game, Effects Full/Medium/Light, Sound On/Off and Exit. Medium is
  where a new install starts: it keeps at most 36 dive splash drops alive (Light 12, Full as many as the game makes), which
  helps the speed (medium.ini, light.ini).
  The choices are saved in settings.ini.
  Set show_menu=no in it to skip the screen; hold SELECT while the game starts to bring it back.

Differences from the desktop game: the ripple when diving is drawn by the processor, with slightly harder edges, and the
aim arrow is a little larger so that its direction reads at this resolution (nodes.ini). The screen is not darkened
while she is submerged; instead she sinks into the ground as a dark, smoky shape (shadow.gd).

Files this port writes (in its own folder): save/, settings.ini, log.txt (last run), log.prev.txt.
Diagnostics: create an empty file named "debug" in this folder to get timing, memory and profile lines in log.txt.

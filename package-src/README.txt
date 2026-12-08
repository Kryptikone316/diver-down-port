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

The game's own hints name keyboard keys: "Z" is the jump button (A) and "X" in the dive hint is the dive button (B).
The button layout can be changed in keymap.ini.

Settings screen
  Before the game starts a small screen offers Start game, Sound On/Off and Exit. The choice is saved in settings.ini.
  Set show_menu=no in it to skip the screen; hold SELECT while the game starts to bring it back.

Differences from the desktop game: the screen ripple effect when diving is not drawn.

Files this port writes (in its own folder): save/, settings.ini, log.txt (last run), log.prev.txt.
Diagnostics: create an empty file named "debug" in this folder to get timing, memory and benchmark lines in log.txt.

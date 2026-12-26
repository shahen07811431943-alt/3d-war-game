# STARFRONT: Unit Command

A Godot 4 mobile-first sci-fi 3D prototype. The core mechanic is direct control switching: select a friendly soldier, tank, scout car, or VTOL aircraft and take control of that unit while the opposing faction moves independently.

## Open the project

1. Install Godot 4.3 or newer (Godot 4.x).
2. Import this folder: `godot/project.godot`.
3. Press F6/F5 to run.

## Controls

- WASD or the on-screen directional buttons: move the selected unit.
- TAB or **NEXT FRIENDLY UNIT**: switch between friendly units.
- Tap/click a friendly unit: select it.
- Aircraft: SPACE / CTRL adjusts altitude when using a keyboard.

## Current prototype scope

- Procedurally generated 3D arena, bases, lighting and sci-fi resource crystals.
- Four controllable unit classes with distinct movement speeds and generated placeholder meshes.
- Friendly-unit selection, direct-control switching, follow camera and mobile HUD.
- Opposing faction units with autonomous wandering behavior.

## Important

This is the first playable foundation, not a finished commercial game. Art assets, animation, pathfinding, tactical AI, audio, missions, save data, touch joystick polish, performance profiling and Android export configuration are follow-up milestones. The final APK size target (~50 MB) must be measured from an actual Android export; it cannot be guaranteed from source size.

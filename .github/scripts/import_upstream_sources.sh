#!/usr/bin/env bash
set -euo pipefail
ROOT="$(git rev-parse --show-toplevel)"
TMP="$RUNNER_TEMP/starfront-upstream"
OUT="$ROOT/third_party_sources"
rm -rf "$TMP"
mkdir -p "$TMP" "$OUT"

clone_at() {
  local url="$1" sha="$2" dir="$3"
  git clone --quiet --depth 1 "$url" "$dir"
  git -C "$dir" fetch --quiet --depth 1 origin "$sha"
  git -C "$dir" checkout --quiet --detach "$sha"
}

# OpenCity: vehicle, city, pedestrian and helicopter systems only.
clone_at https://github.com/webgl-games/opencity.git ba9514cdd88ecc2d40ecad503a644449fc98e665 "$TMP/opencity"
mkdir -p "$OUT/opencity/scripts" "$OUT/opencity/scenes" "$OUT/opencity/assets/characters"
for f in car.gd chase_camera.gd city.gd follow_camera.gd game.gd heli.gd hud.gd parked_cars.gd ped.gd peds.gd props.gd traffic.gd traffic_car.gd; do
  cp "$TMP/opencity/scripts/$f" "$OUT/opencity/scripts/"
done
cp "$TMP/opencity/scenes/car.tscn" "$TMP/opencity/scenes/truck.tscn" "$OUT/opencity/scenes/"
cp "$TMP/opencity/assets/characters/UAL1_Standard.glb" "$TMP/opencity/assets/characters/"
cp "$TMP/opencity/assets/characters/UAL1_Standard.glb.import" "$OUT/opencity/assets/characters/"
cp "$TMP/opencity/assets/characters/LICENSE-Quaternius-UAL.txt" "$OUT/opencity/assets/characters/"
cp "$TMP/opencity/LICENSE" "$TMP/opencity/CREDITS.md" "$OUT/opencity/"

# Flight controller logic (no combat model or weapon assets).
clone_at https://github.com/UtMan88/Godot3DFlightControls.git 0df10c7aca05b3851b265f493deb7a6f1c1842c0 "$TMP/flight"
mkdir -p "$OUT/flight-controls/scripts"
cp "$TMP/flight/LICENSE" "$OUT/flight-controls/"
cp "$TMP/flight/scripts/math_lib.gd" "$TMP/flight/scripts/move_along_object_forward.gd" "$TMP/flight/scripts/player_flight_controller.gd" "$TMP/flight/scripts/smooth_follow.gd" "$OUT/flight-controls/scripts/"

# Procedural terrain/grass/tree generator source (kept isolated until adapted).
clone_at https://github.com/bsubard/Godot-3D-Infinite-Procedural-Terrain-With-Trees-and-Grass.git 71ff8c816839a8e45c1900c37d1671286371ed89 "$TMP/terrain"
mkdir -p "$OUT/procedural-terrain"
for f in Chunk.gd Chunk.gd.uid Chunk.tscn ChunkManager.gd ChunkManager.gd.uid Main.tscn Player.gd Player.gd.uid Player.tscn Chunk.gdshader grass.gdshader LICENSE README.md; do
  [ ! -f "$TMP/terrain/$f" ] || cp "$TMP/terrain/$f" "$OUT/procedural-terrain/"
done

# Terrain texture set from the MIT-licensed Adventure Game project; C# runtime excluded.
clone_at https://github.com/ProWille/Godot-Adventure-Game.git 774112bc3d689c2690f8b40a3955f321dfc51542 "$TMP/adventure"
mkdir -p "$OUT/adventure-terrain-textures"
cp "$TMP/adventure/LICENSE" "$OUT/adventure-terrain-textures/"
cp "$TMP/adventure/assets/Blockbench/terrain/"*.png "$OUT/adventure-terrain-textures/"

cat > "$OUT/ATTRIBUTION.md" <<'EOF'
# Third-party source attribution

These components were imported as source references for selective adaptation. They are not all wired into the active game scene yet.

| Component | Upstream | Pinned revision | License / scope |
|---|---|---|---|
| OpenCity vehicle/city/heli scripts and Quaternius character GLB | https://github.com/webgl-games/opencity | ba9514cdd88ecc2d40ecad503a644449fc98e665 | MIT code; character asset has its own included Quaternius UAL terms |
| Flight controller scripts | https://github.com/UtMan88/Godot3DFlightControls | 0df10c7aca05b3851b265f493deb7a6f1c1842c0 | MIT |
| Procedural terrain, grass and trees | https://github.com/bsubard/Godot-3D-Infinite-Procedural-Terrain-With-Trees-and-Grass | 71ff8c816839a8e45c1900c37d1671286371ed89 | MIT |
| Terrain textures only (C# runtime excluded) | https://github.com/ProWille/Godot-Adventure-Game | 774112bc3d689c2690f8b40a3955f321dfc51542 | MIT |

The OpenCity player combat script and all combat actions are deliberately excluded. The flight import contains controller logic only; no fighter/weapon model is imported. The C# Adventure Game runtime is excluded because the active project uses standard GDScript Godot.

Review the included upstream LICENSE files and the Quaternius asset terms before redistribution.
EOF

rm -rf "$TMP"

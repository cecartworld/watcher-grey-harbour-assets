#!/usr/bin/env bash
# Pull Ops' Grey Harbour world delivery (v6, or v6.1 in the same folder layout) into godot-pier.
# Copies only (Ops' folder is never written), then rebuilds the two derived GLBs:
#   assets/harbour/harbour-set-v6.glb  <- full world GLB minus expansion, colliders and empties (tools/v6/glb_subset.py)
#   assets/town/town.glb + town_lamps.json <- expansion GLB through tools/blender/build_town.py (period palette, chunks)
# Everything else is a straight file copy, so a v6.1 swap is:   SRC=../world-expansion-v6 tools/v6/import_ops_v6.sh
# then a headless import (godot --headless --import) and the tests.  Set SKIP_TOWN=1 to skip the Blender step.
set -euo pipefail
cd "$(dirname "$0")/../.."
SRC=${SRC:-../world-expansion-v6}
BLENDER=${BLENDER:-/workspace/tools/blender/current/blender}
need_mem() {   # wait (not spin) until ~3 GB is free: the box has no swap and Ops may be running Blender
  while [ "$(free -m | awk '/Mem:/{print $7}')" -lt "${1:-3000}" ]; do echo "[import] low memory, waiting 60 s"; sleep 60; done
}
cp -v "$SRC/harbour-world-v6-colliders.glb" assets/town/town_colliders_v6.glb
mkdir -p assets/townsfolk_v6/townsfolk assets/gulls assets/whale assets/bureau/crabs
cp -v "$SRC"/townsfolk/*.glb assets/townsfolk_v6/townsfolk/
cp -v "$SRC/routes_v6.json" "$SRC/personalities.json" "$SRC/piers_berths.json" assets/townsfolk_v6/
cp -v "$SRC/gulls/seagull_v6.glb" "$SRC/gulls/gull_food_v6.glb" "$SRC/gull_spots.json" assets/gulls/
cp -v "$SRC/whale/whale_v6.glb" "$SRC/whale_band.json" assets/whale/
cp -v "$SRC/bureau/bureau_of_sand.glb" "$SRC/bureau/bureau_of_sand.json" "$SRC/bureau/crab_lunch_route.json" assets/bureau/
cp -v "$SRC"/bureau/crabs/*.glb assets/bureau/crabs/
# Ops' add-on scripts (class_name GullManager / SeagullController / WhaleController), unmodified copies
cp -v "$SRC/godot/gull_manager.gd" "$SRC/godot/seagull_controller.gd" "$SRC/godot/whale_controller.gd" scripts/
# v6.1: PSY-CORP rig on the horizon (Ops' loader psycorp_rig.gd, unmodified; main.gd points it at assets/psycorp/)
if [ -f "$SRC/psycorp/psycorp_rig_v6.glb" ]; then
  mkdir -p assets/psycorp
  cp -v "$SRC/psycorp/psycorp_rig_v6.glb" "$SRC/psycorp/psycorp_rig_v6.json" assets/psycorp/
  cp -v "$SRC/godot/psycorp_rig.gd" scripts/
  [ -f "$SRC/godot/psycorp_fade.gdshader" ] && cp -v "$SRC/godot/psycorp_fade.gdshader" scripts/   # v6.2: preloaded by psycorp_rig.gd
fi
# interiors (Ops' ../interiors/glb/INT_*.glb + .json), loaded as their own scenes by scripts/interior_door.gd
INT=${INT:-$SRC/../interiors/glb}
if [ -d "$INT" ]; then
  mkdir -p assets/interiors
  cp -v "$INT"/INT_*.glb "$INT"/INT_*.json assets/interiors/
  cp -v "$INT"/Salvoltar_Figure*.glb assets/interiors/ 2>/dev/null || true   # INT_ARCADE's swappable figure
fi
python3 tools/v6/glb_subset.py "$SRC/harbour-world-v6.glb" assets/harbour/harbour-set-v6.glb \
  --minus "$SRC/harbour-world-v6-expansion.glb" --drop-prefix GH_COL_ --drop-empties
if [ "${SKIP_TOWN:-0}" != 1 ]; then
  need_mem 3000
  nice -n 15 "$BLENDER" -b -t 2 -P tools/blender/build_town.py -- "$SRC/harbour-world-v6-expansion.glb" \
    assets/town/town.glb assets/town/town_lamps.json 2>&1 | grep -v "^Info\|^$" | tail -40
fi
echo "[import] done; now run: godot --headless --path . --import"

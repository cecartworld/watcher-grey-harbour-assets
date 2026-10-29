# Kraken Claw (P2.248-P2.254) - Arthur, procedural Blender 4.5 (not wired into scenes)
Cabinet: models/kraken_claw_cabinet.glb, 1.0 W x 0.85 D x ~2.4 H m, Y-up, origin floor centre, front faces -Z (Godot).
Hierarchy: KrakenClaw > Cabinet_Body, Cabinet_Glass, Cabinet_Crest, Prize_Floor, Prize_Chute > Prize_DropHole, Prize_Door, Control_Box, Joystick (pivot base), Coin_Slot, Claw_Rails_X, Claw_Gantry_X (move X) > Claw_Carriage_Z (move Z) > Claw_Cable (origin top; scale Y = drop) + Claw_Head (move Y) > Claw_Hub, Claw_Finger_0/1/2 (origin at hinge; rotate local X to open/close).
Markers: Marker_ClawHome, Marker_DropPoint, Marker_PlayMin, Marker_PlayMax. Play floor top y=0.99, claw head rest y=1.40.
Props: models/prop_*.glb, origin bottom centre; dims in models/props_dims.json (Blender XYZ, Z=up).
Rebuild: blender -b -P scripts/build_kraken_claw.py

v2 (2026-10-29): scrollwork trim, pilasters, finials, painted octopus panels (textures/octopus_panel.jpg, inside Cabinet_Body). Node names/origins/markers unchanged. v1 kept in models/v1, renders/v1. Tripo refs in tripo-refs/<slug>/front.png. scripts/swap_tripo_prop.py swaps a Tripo GLB into a prop or Cabinet_Crest (backs up to models/pre_swap).

v3 (2026-10-29): Tripo crest + helmet/raven/octopus/whale swapped in via swap_tripo_prop.py (decimated to 40k faces, 1K JPEG textures). Raw Tripo sources kept off-repo in harbour-finish/tripo-src/kraken-claw/. Pre-swap primitives in models/pre_swap.

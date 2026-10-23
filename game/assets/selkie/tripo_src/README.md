# Selkie Tripo import (Arthur, harbour-finish-selkie-tripo)
Source: Watcher cleanup /workspace/harbour-finish/tripo/selkie/clean/ (LOD0 15k / LOD1 5k, 53-bone Human.rig_export, 2K albedo/normal/ORM).
Polish: skin_green.py restores murky sea-green skin (mask from Tripo 4K source, sat/hue-gated, ~7% of atlas; gown/props unchanged, max lum 0.68). glb_swap_albedo.py swaps that albedo into both GLBs (geometry/skin untouched).
Preview: tests/preview_selkie_tripo.gd (standalone, runtime-instanced beside the Watcher; main.tscn untouched).
Walk: Watcher Kimodo walk retargets by bone name, rotations only (pelvis position keys throw her off). Issues: head slumps forward, clasped arms crumple into chest, gown stretches on strides (legs-weighted, needs skirt bones/cloth), satchel 50/50 hands, white specular streaks on gown folds mid-stride.

## v2 (Watcher cleanup v2, CEC canon)
GLBs replaced with Watcher's v2 LOD0/LOD1 as delivered: light-green skin + dark seafoam hair already graded, so my skin_green.py regrade is NOT applied any more (scripts kept for record). Walk = baked in-place `selkie_walk_wavy` (32 f @24), preview drives the root at 0.9 m/s. Gown sways via reweighting.
Issues: green specks on the gown's seafoam trims/shells (texture-space, not fixed); hands stay clasped so arm flow is subtle; gown still skinned, not cloth.

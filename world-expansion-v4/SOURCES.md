# Sources - Grey Harbour world v4

Everything v4 adds was made with free tools on this box (Blender 4.5.14 LTS, MPFB 2, Python, Godot 4.7.2 for an import test). **No account, API key, payment, browser login, upload or publishing was used.**

## Polyfork assets (new in v4)

All are **FREE** Polyfork assets (`"free": true, "plan": "free"`). Found with the public keyless catalogue API (`GET https://polyfork.dev/api/assets?free=1&page=1..16`, 794 free assets, copy in `polyfork/meta/free_all.json`; detail `GET /api/assets/<id>`) and downloaded from the public `/cdn/<id>.glb` route, exactly as v1-v3 did. Licence (Polyfork free tier): *use in commercial projects, no attribution required; no redistribution of the asset files themselves* - so the raw `polyfork/*.glb` files stay on this box and must not be published as standalone files (baked into the game world GLB is fine).

The free catalogue has **no characters/people and no telephone booth**, so the townsfolk are MPFB-based and the beach booth is a copy of v2's own booth mesh.

| # | Asset id | Name | Kit | Tris | Instances | Page / GLB | Used for | Meta |
|---|---|---|---|---|---|---|---|---|
| 1 | `timber-deck-tile-39324d` | Timber Deck Tile | modern-restaurant-cafe-01ea4c | 102 | 9 | https://polyfork.dev/asset/timber-deck-tile-39324d (GLB: https://polyfork.dev/cdn/timber-deck-tile-39324d.glb) | boards nailed over the broken ground-floor windows (warehouse, tavern, Times) (`V4_Fronts`) | `polyfork/meta/timber-deck-tile-39324d.json` |
| 2 | `landscape-block-retaining-wall-2732a2` | Landscape Block Retaining Wall | neighborhood-pathways-kit-a992cf | 460 | 2 | https://polyfork.dev/asset/landscape-block-retaining-wall-2732a2 (GLB: https://polyfork.dev/cdn/landscape-block-retaining-wall-2732a2.glb) | rough stone plinth under the Ship Chandler shopfront (`V4_Fronts`) | `polyfork/meta/landscape-block-retaining-wall-2732a2.json` |
| 3 | `dead-tree-6795fa` | Dead Tree | nature-forest-kit-f29d6a | 536 | 1 | https://polyfork.dev/asset/dead-tree-6795fa (GLB: https://polyfork.dev/cdn/dead-tree-6795fa.glb) | the dead tree growing up through the drowned booth floor and out of its roof (`V4_BeachBooth`) | `../world-expansion/polyfork/meta/dead-tree-6795fa.json` |
| 4 | `log-stump-1d65a5` | Log Stump | cozy-farm-cc979f | 531 | 1 | https://polyfork.dev/asset/log-stump-1d65a5 (GLB: https://polyfork.dev/cdn/log-stump-1d65a5.glb) | root flare spilling out of the booth door onto the shingle (`V4_BeachBooth`) | `polyfork/meta/log-stump-1d65a5.json` |
| 5 | `sand-terrain-blob-f6255a` | Sand Terrain Blob | pirate-cove-2ebea4 | 539 | 2 | https://polyfork.dev/asset/sand-terrain-blob-f6255a (GLB: https://polyfork.dev/cdn/sand-terrain-blob-f6255a.glb) | shingle heaps half-burying the booth (`V4_BeachBooth`) | `../world-expansion/polyfork/meta/sand-terrain-blob-f6255a.json` |

Downloaded for evaluation but **not used** in the v4 files (same free licence; files in `polyfork/`, meta in `polyfork/meta/`, thumbnails in `polyfork/renders/`): `plank-walkway-tile-667ff1`, `oak-plank-floor-tile-70ee12`, `maple-tree-65fa12`, `broad-canopy-shade-tree-e7c4a2`, `tree-stump-8c0513`, `ornamental-front-yard-tree-c6781a`, `red-brick-bank-bb28b3`, `leafy-bush-d37bba`, `plank-trough-baf3d5`.

Everything from v1/v2/v3 inside the v4 world is unchanged and keeps its sources in `../world-expansion/SOURCES.md` and `../polyfork-harbour/SOURCES.md`. v3 parts that v4 replaced (143 objects: the modern window bands, doors, shutters, chandlery awnings, and the dashed flagstone/sett tiles) are kept in the blend's `V4_Retired` collection (never exported).

## Characters (townsfolk)

| What | Source | Licence |
|---|---|---|
| Base bodies, 53-bone `game_engine` rig, low-poly eyes | **MPFB 2** (MakeHuman for Blender) system assets, installed in `/workspace/tools/blender/.../extensions/.../mpfb` | MakeHuman base mesh and MPFB system assets are **CC0** |
| Clothing, hats, bonnet, shawl, aprons, hair/beards | Procedural, `scripts/build_townsperson.py` (body-surface shells, lathes, tubes) | made here, no third-party asset |
| Walk motion | **CMU Graphics Lab Motion Capture Database**, subject 91 trial 14, via Bruce Hahne's BVH conversion, already retargeted by `../rig-walk/` (action `Watcher_Walk` in `../rig-walk/work/char_anim.blend`, appended read-only) | Free for research and commercial use. CMU asks for the credit: *"The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217."* (see `../rig-walk/mocap/READMEFIRST.txt`) |
| Idle clip | keyed procedurally from the walk's passing frame | made here |

## Reference images (not shipped, study only)

Stills pulled with ffmpeg from CEC's own videos into `refs/` (contact sheet `refs/people-ref-sheet.jpg`): the episode videos in `../videos/` and `/home/box/Downloads/imagine-*.mp4`, plus `../flow-stills/`, `../flow-images/` and `../lore-of-grey-harbour/`. Used only to match silhouettes and clothing.

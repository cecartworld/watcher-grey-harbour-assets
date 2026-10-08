# Polyfork sources - Grey Harbour world v3 (expansion)

All 67 assets below are **FREE** Polyfork assets (`"free": true, "plan": "free"` in each detail JSON, copies in
`polyfork/meta/<id>.json`). They were found with the public keyless catalogue API (`GET https://polyfork.dev/api/assets?free=1&page=N`,
`GET /api/kits/...`, `GET /api/assets/<id>`) and downloaded on 30 Sep 2026 from the public `/cdn/<id>.glb` route - exactly how
v1/v2 fetched theirs (see `../polyfork-harbour/SOURCES.md`). **No account, API key, payment, browser login or paid ("pro") asset was used.**
Hero thumbnails are in `polyfork/renders/`. This table is generated from what the build script actually instanced
(`work/sources_used_v3.json`, written by `scripts/build_world_v3.py`) by `scripts/make_sources_md.py`.

The v2 set inside the v3 files (pier, its 11 Polyfork props, galleon, lighthouse, telephone booth, RETURN WHEN READY crate, Pier Thing)
is unchanged; its sources stay listed in `../polyfork-harbour/SOURCES.md`.

| # | Asset id | Name | Kit | Tris (orig) | Instances | Page / original GLB | What it became |
|---|---|---|---|---|---|---|---|
| 1 | `admiralty-anchor-bd6882` | Admiralty Anchor | coral-reef-a7128a | 560 | 1 | https://polyfork.dev/asset/admiralty-anchor-bd6882 (GLB: https://polyfork.dev/cdn/admiralty-anchor-bd6882.glb) | anchor on the plaza edge (red stripped to iron) |
| 2 | `area-railing-a771da` | Area Railing | nyc-city-kit-fbca88 | 524 | 3 | https://polyfork.dev/asset/area-railing-a771da (GLB: https://polyfork.dev/cdn/area-railing-a771da.glb) | iron rails on the stair landings |
| 3 | `barrel-8d63c4` | Barrel | pirate-cove-2ebea4 | 552 | 5 | https://polyfork.dev/asset/barrel-8d63c4 (GLB: https://polyfork.dev/cdn/barrel-8d63c4.glb) | barrels |
| 4 | `barrel-aadc94` | Barrel | medieval-village-kit-ca0b43 | 564 | 3 | https://polyfork.dev/asset/barrel-aadc94 (GLB: https://polyfork.dev/cdn/barrel-aadc94.glb) | barrels / rain barrel |
| 5 | `battery-wall-section-51b723` | Battery Wall Section | pirate-cove-2ebea4 | 576 | 21 | https://polyfork.dev/asset/battery-wall-section-51b723 (GLB: https://polyfork.dev/cdn/battery-wall-section-51b723.glb) | the crenellated harbour SEA WALL along the quay edge (y=-16) with a gap for the pier, plus the east retaining wall down to the beach; stretched, re-tilted, weathered stone |
| 6 | `beach-grass-tuft-0e699f` | Beach Grass Tuft | pirate-cove-2ebea4 | 494 | 9 | https://polyfork.dev/asset/beach-grass-tuft-0e699f (GLB: https://polyfork.dev/cdn/beach-grass-tuft-0e699f.glb) | grey-green grass tufts |
| 7 | `beach-hut-fc7649` | Beach Hut | coast-and-boardwalk-d883fd | 652 | 3 | https://polyfork.dev/asset/beach-hut-fc7649 (GLB: https://polyfork.dev/cdn/beach-hut-fc7649.glb) | two NET SHEDS on stilts on the shingle beach + a back-row cottage (same sag/stilt reshape as v1's storehouse) |
| 8 | `blackout-lamp-post-3af3ca` | Blackout Lamp Post | world-war-ii-ba2289 | 360 | 2 | https://polyfork.dev/asset/blackout-lamp-post-3af3ca (GLB: https://polyfork.dev/cdn/blackout-lamp-post-3af3ca.glb) | UNLIT lamps on the cliff-top lookout |
| 9 | `boardwalk-plank-tile-678e52` | Boardwalk Plank Tile | frontier-town-a0085b | 380 | 5 | https://polyfork.dev/asset/boardwalk-plank-tile-678e52 (GLB: https://polyfork.dev/cdn/boardwalk-plank-tile-678e52.glb) | shingle-beach boardwalk |
| 10 | `boardwalk-railing-run-4851f1` | Boardwalk Railing Run | coast-and-boardwalk-d883fd | 568 | 1 | https://polyfork.dev/asset/boardwalk-railing-run-4851f1 (GLB: https://polyfork.dev/cdn/boardwalk-railing-run-4851f1.glb) | beach boardwalk rail |
| 11 | `bottle-ca0f79` | Bottle | (no kit) | 180 | 1 | https://polyfork.dev/asset/bottle-ca0f79 (GLB: https://polyfork.dev/cdn/bottle-ca0f79.glb) | a second message bottle at the waterline |
| 12 | `cafe-storefront-unit-443728` | Cafe Storefront Unit | modern-restaurant-cafe-01ea4c | 400 | 3 | https://polyfork.dev/asset/cafe-storefront-unit-443728 (GLB: https://polyfork.dev/cdn/cafe-storefront-unit-443728.glb) | shells of WAREHOUSE No.3 (stretched to 13x10x8 m), the SHIP CHANDLER and the back-row warehouse; subdivided, twisted, leaned, re-roofed, windows made dead glass |
| 13 | `camouflage-net-canopy-ce6249` | Camouflage Net Canopy | world-war-ii-ba2289 | 592 | 2 | https://polyfork.dev/asset/camouflage-net-canopy-ce6249 (GLB: https://polyfork.dev/cdn/camouflage-net-canopy-ce6249.glb) | hung fishing nets over frames (camo colours stripped to grey twine) |
| 14 | `cargo-crate-9afc44` | Cargo Crate | pirate-cove-2ebea4 | 536 | 6 | https://polyfork.dev/asset/cargo-crate-9afc44 (GLB: https://polyfork.dev/cdn/cargo-crate-9afc44.glb) | cargo crates |
| 15 | `cargo-sack-3cd3ab` | Cargo Sack | pirate-cove-2ebea4 | 444 | 3 | https://polyfork.dev/asset/cargo-sack-3cd3ab (GLB: https://polyfork.dev/cdn/cargo-sack-3cd3ab.glb) | sacks |
| 16 | `cattail-reed-6abbb3` | Cattail Reed | nature-forest-kit-f29d6a | 388 | 3 | https://polyfork.dev/asset/cattail-reed-6abbb3 (GLB: https://polyfork.dev/cdn/cattail-reed-6abbb3.glb) | reeds |
| 17 | `corner-restaurant-unit-d85304` | Corner Restaurant Unit | modern-restaurant-cafe-01ea4c | 562 | 2 | https://polyfork.dev/asset/corner-restaurant-unit-d85304 (GLB: https://polyfork.dev/cdn/corner-restaurant-unit-d85304.glb) | shells of the TAVERN and the GREY HARBOUR TIMES office; twisted, leaned, re-roofed |
| 18 | `dead-tree-6795fa` | Dead Tree | nature-forest-kit-f29d6a | 536 | 2 | https://polyfork.dev/asset/dead-tree-6795fa (GLB: https://polyfork.dev/cdn/dead-tree-6795fa.glb) | dead trees on the beach and cliff top |
| 19 | `dive-marker-buoy-21beb7` | Dive Marker Buoy | coral-reef-a7128a | 514 | 4 | https://polyfork.dev/asset/dive-marker-buoy-21beb7 (GLB: https://polyfork.dev/cdn/dive-marker-buoy-21beb7.glb) | harbour buoys + one leaning outside the chandlery |
| 20 | `dock-lantern-post-5e58a4` | Dock Lantern Post | pirate-cove-2ebea4 | 246 | 2 | https://polyfork.dev/asset/dock-lantern-post-5e58a4 (GLB: https://polyfork.dev/cdn/dock-lantern-post-5e58a4.glb) | two UNLIT lanterns flanking the pier head (the one lit lantern stays v2's on the pier) |
| 21 | `dock-platform-section-b36e7c` | Dock Platform Section | nature-forest-kit-f29d6a | 410 | 15 | https://polyfork.dev/asset/dock-platform-section-b36e7c (GLB: https://polyfork.dev/cdn/dock-platform-section-b36e7c.glb) | boathouse walkways (shared mesh) and the cliff-stair landings |
| 22 | `door-set-single-04e5f0` | Door Set | university-959b66 | 398 | 3 | https://polyfork.dev/asset/door-set-single-04e5f0 (GLB: https://polyfork.dev/cdn/door-set-single-04e5f0.glb) | doors of the tavern, Times and back warehouse |
| 23 | `driftwood-log-90340b` | Driftwood Log | pirate-cove-2ebea4 | 522 | 3 | https://polyfork.dev/asset/driftwood-log-90340b (GLB: https://polyfork.dev/cdn/driftwood-log-90340b.glb) | driftwood |
| 24 | `drying-net-rack-93ec3b` | Drying Net Rack | pirate-cove-2ebea4 | 576 | 4 | https://polyfork.dev/asset/drying-net-rack-93ec3b (GLB: https://polyfork.dev/cdn/drying-net-rack-93ec3b.glb) | net racks on the quay and beach (net greyed to twine) |
| 25 | `external-staircase-89f471` | External Staircase | japanese-suburban-city-street-baa482 | 454 | 3 | https://polyfork.dev/asset/external-staircase-89f471 (GLB: https://polyfork.dev/cdn/external-staircase-89f471.glb) | the three zig-zag flights of the CLIFF STAIRS |
| 26 | `fallen-log-1685fb` | Fallen Log | nature-forest-kit-f29d6a | 484 | 1 | https://polyfork.dev/asset/fallen-log-1685fb (GLB: https://polyfork.dev/cdn/fallen-log-1685fb.glb) | beach log seat |
| 27 | `fire-escape-section-0b473a` | Fire Escape Section | nyc-city-kit-fbca88 | 588 | 1 | https://polyfork.dev/asset/fire-escape-section-0b473a (GLB: https://polyfork.dev/cdn/fire-escape-section-0b473a.glb) | iron gallery/ladder on Warehouse No.3, in Net Alley |
| 28 | `firewood-stack-810f49` | Firewood Stack | cozy-farm-cc979f | 580 | 1 | https://polyfork.dev/asset/firewood-stack-810f49 (GLB: https://polyfork.dev/cdn/firewood-stack-810f49.glb) | tavern firewood |
| 29 | `flagstone-floor-tile-2a04ea` | Flagstone Floor Tile | dungeon-crypt-c27d93 | 138 | 116 | https://polyfork.dev/asset/flagstone-floor-tile-2a04ea (GLB: https://polyfork.dev/cdn/flagstone-floor-tile-2a04ea.glb) | quay-street flagstones (shared mesh, jittered) and the water-step treads |
| 30 | `forest-outhouse-e968d1` | Forest Outhouse | nature-forest-kit-f29d6a | 568 | 1 | https://polyfork.dev/asset/forest-outhouse-e968d1 (GLB: https://polyfork.dev/cdn/forest-outhouse-e968d1.glb) | a leaning privy shed at the foot of the cliff stairs |
| 31 | `freight-crate-and-sack-f49cbb` | Freight Crate and Sack Stack | frontier-town-a0085b | 522 | 1 | https://polyfork.dev/asset/freight-crate-and-sack-f49cbb (GLB: https://polyfork.dev/cdn/freight-crate-and-sack-f49cbb.glb) | warehouse-front freight stack |
| 32 | `gangplank-572d4e` | Gangplank | pirate-cove-2ebea4 | 486 | 1 | https://polyfork.dev/asset/gangplank-572d4e (GLB: https://polyfork.dev/cdn/gangplank-572d4e.glb) | boathouse slipway ramp |
| 33 | `glazed-shopfront-screen-ecd5d3` | Glazed Shopfront Screen | modern-restaurant-cafe-01ea4c | 476 | 3 | https://polyfork.dev/asset/glazed-shopfront-screen-ecd5d3 (GLB: https://polyfork.dev/cdn/glazed-shopfront-screen-ecd5d3.glb) | chandlery shop windows |
| 34 | `hanging-shop-sign-18d2b0` | Hanging Shop Sign | frontier-town-a0085b | 590 | 1 | https://polyfork.dev/asset/hanging-shop-sign-18d2b0 (GLB: https://polyfork.dev/cdn/hanging-shop-sign-18d2b0.glb) | chandlery bracket sign (ROPE / NETS / OIL) |
| 35 | `hanging-signboard-c10e01` | Hanging Signboard | pirate-cove-2ebea4 | 412 | 1 | https://polyfork.dev/asset/hanging-signboard-c10e01 (GLB: https://polyfork.dev/cdn/hanging-signboard-c10e01.glb) | TAVERN sign post |
| 36 | `jolly-roger-pole-803c5a` | Jolly Roger Pole | pirate-cove-2ebea4 | 508 | 1 | https://polyfork.dev/asset/jolly-roger-pole-803c5a (GLB: https://polyfork.dev/cdn/jolly-roger-pole-803c5a.glb) | cliff-top flagpole with a dark tattered flag |
| 37 | `lamp-post-c9e409` | Lamp Post | medieval-village-kit-ca0b43 | 478 | 5 | https://polyfork.dev/asset/lamp-post-c9e409 (GLB: https://polyfork.dev/cdn/lamp-post-c9e409.glb) | UNLIT street lamps (glass made dead dark glass, no emission) |
| 38 | `lantern-post-f47665` | Lantern Post | nature-forest-kit-f29d6a | 482 | 3 | https://polyfork.dev/asset/lantern-post-f47665 (GLB: https://polyfork.dev/cdn/lantern-post-f47665.glb) | UNLIT lantern posts at the stair foot, beach boardwalk and boathouse |
| 39 | `large-boulder-a29b99` | Large Boulder | nature-forest-kit-f29d6a | 295 | 3 | https://polyfork.dev/asset/large-boulder-a29b99 (GLB: https://polyfork.dev/cdn/large-boulder-a29b99.glb) | boulders on the cliff top |
| 40 | `large-coastal-boulder-a2cab1` | Large Coastal Boulder | pirate-cove-2ebea4 | 190 | 8 | https://polyfork.dev/asset/large-coastal-boulder-a2cab1 (GLB: https://polyfork.dev/cdn/large-coastal-boulder-a2cab1.glb) | boulders on the beach and at the sea-wall foot |
| 41 | `log-plank-bridge-a5f74f` | Log Plank Bridge | nature-forest-kit-f29d6a | 480 | 1 | https://polyfork.dev/asset/log-plank-bridge-a5f74f (GLB: https://polyfork.dev/cdn/log-plank-bridge-a5f74f.glb) | step bridge from the quay down to the beach |
| 42 | `market-stall-94937d` | Market Stall | medieval-village-kit-ca0b43 | 592 | 1 | https://polyfork.dev/asset/market-stall-94937d (GLB: https://polyfork.dev/cdn/market-stall-94937d.glb) | fish stall on the plaza edge (striped awning greyed to sackcloth) |
| 43 | `mooring-post-2b83a4` | Mooring Post | pirate-cove-2ebea4 | 508 | 25 | https://polyfork.dev/asset/mooring-post-2b83a4 (GLB: https://polyfork.dev/cdn/mooring-post-2b83a4.glb) | quay bollards and the boathouse piles |
| 44 | `moss-patch-3ecaf4` | Moss Patch | dungeon-crypt-c27d93 | 565 | 7 | https://polyfork.dev/asset/moss-patch-3ecaf4 (GLB: https://polyfork.dev/cdn/moss-patch-3ecaf4.glb) | moss at wall bases |
| 45 | `newsstand-6dfd65` | Newsstand | nyc-city-kit-fbca88 | 560 | 1 | https://polyfork.dev/asset/newsstand-6dfd65 (GLB: https://polyfork.dev/cdn/newsstand-6dfd65.glb) | the BUREAU OF SAND permit kiosk on the plaza edge |
| 46 | `open-carport-c16151` | Open Carport | neighborhood-pathways-kit-a992cf | 530 | 1 | https://polyfork.dev/asset/open-carport-c16151 (GLB: https://polyfork.dev/cdn/open-carport-c16151.glb) | the BOATHOUSE frame over the water (stretched to 12x8 m) |
| 47 | `pier-rope-railing-616f5d` | Pier Rope Railing | pirate-cove-2ebea4 | 598 | 2 | https://polyfork.dev/asset/pier-rope-railing-616f5d (GLB: https://polyfork.dev/cdn/pier-rope-railing-616f5d.glb) | rope rails at the boathouse water door |
| 48 | `porch-awning-run-4c0d13` | Porch Awning Run | frontier-town-a0085b | 362 | 7 | https://polyfork.dev/asset/porch-awning-run-4c0d13 (GLB: https://polyfork.dev/cdn/porch-awning-run-4c0d13.glb) | tavern and Times porches |
| 49 | `public-notice-board-d21c89` | Public Notice Board | world-war-ii-ba2289 | 382 | 1 | https://polyfork.dev/asset/public-notice-board-d21c89 (GLB: https://polyfork.dev/cdn/public-notice-board-d21c89.glb) | plaza notice board |
| 50 | `rock-spire-13819c` | Rock Spire | nature-forest-kit-f29d6a | 378 | 6 | https://polyfork.dev/asset/rock-spire-13819c (GLB: https://polyfork.dev/cdn/rock-spire-13819c.glb) | rock spires along the cliff foot |
| 51 | `roller-shutter-c58b4f` | Roller Shutter | japanese-suburban-city-street-baa482 | 400 | 2 | https://polyfork.dev/asset/roller-shutter-c58b4f (GLB: https://polyfork.dev/cdn/roller-shutter-c58b4f.glb) | Warehouse No.3 loading doors |
| 52 | `sailboat-3ee283` | Sailboat | (no kit) | 122 | 4 | https://polyfork.dev/asset/sailboat-3ee283 (GLB: https://polyfork.dev/cdn/sailboat-3ee283.glb) | three rowboats (mast/sail cut away, x14-15) and a moored sloop (x25) |
| 53 | `sand-terrain-blob-f6255a` | Sand Terrain Blob | pirate-cove-2ebea4 | 539 | 2 | https://polyfork.dev/asset/sand-terrain-blob-f6255a (GLB: https://polyfork.dev/cdn/sand-terrain-blob-f6255a.glb) | grey shingle banks on the beach |
| 54 | `sea-stack-369791` | Sea Stack | pirate-cove-2ebea4 | 571 | 4 | https://polyfork.dev/asset/sea-stack-369791 (GLB: https://polyfork.dev/cdn/sea-stack-369791.glb) | four sea stacks at the cove mouth (scaled 2-3x, eroded) |
| 55 | `shop-awning-f47171` | Shop Awning | nyc-city-kit-fbca88 | 180 | 2 | https://polyfork.dev/asset/shop-awning-f47171 (GLB: https://polyfork.dev/cdn/shop-awning-f47171.glb) | chandlery awnings |
| 56 | `sidewalk-cellar-hatch-c717a8` | Sidewalk Cellar Hatch | nyc-city-kit-fbca88 | 508 | 1 | https://polyfork.dev/asset/sidewalk-cellar-hatch-c717a8 (GLB: https://polyfork.dev/cdn/sidewalk-cellar-hatch-c717a8.glb) | cellar hatch in Net Alley |
| 57 | `stone-fence-panel-56d138` | Stone Fence Panel | japanese-suburban-city-street-baa482 | 400 | 5 | https://polyfork.dev/asset/stone-fence-panel-56d138 (GLB: https://polyfork.dev/cdn/stone-fence-panel-56d138.glb) | low stone wall along the cliff-top lookout |
| 58 | `stone-paving-tile-5af0d1` | Stone Paving Tile | medieval-japan-cb01ad | 464 | 24 | https://polyfork.dev/asset/stone-paving-tile-5af0d1 (GLB: https://polyfork.dev/cdn/stone-paving-tile-5af0d1.glb) | pier-head plaza setts (shared, decimated mesh) |
| 59 | `stone-water-trough-aeabaa` | Stone Water Trough | dungeon-crypt-c27d93 | 550 | 1 | https://polyfork.dev/asset/stone-water-trough-aeabaa (GLB: https://polyfork.dev/cdn/stone-water-trough-aeabaa.glb) | stone trough by the Times |
| 60 | `tiled-roof-section-6f1121` | Tiled Roof Section | japanese-suburban-city-street-baa482 | 548 | 26 | https://polyfork.dev/asset/tiled-roof-section-6f1121 (GLB: https://polyfork.dev/cdn/tiled-roof-section-6f1121.glb) | all the gable roofs (mirrored pairs per 4 m bay), ridge-sagged, as wet slate |
| 61 | `timber-crate-ba0739` | Timber Crate | dungeon-crypt-c27d93 | 588 | 2 | https://polyfork.dev/asset/timber-crate-ba0739 (GLB: https://polyfork.dev/cdn/timber-crate-ba0739.glb) | crates |
| 62 | `timber-utility-pole-a93693` | Timber Utility Pole | neighborhood-pathways-kit-a992cf | 588 | 3 | https://polyfork.dev/asset/timber-utility-pole-a93693 (GLB: https://polyfork.dev/cdn/timber-utility-pole-a93693.glb) | TELEPHONE POLES carrying the line from the cliff top down to the pier head (ties to the TELEPHONE booth lore) |
| 63 | `tool-shed-f61f49` | Tool Shed | cozy-farm-cc979f | 462 | 4 | https://polyfork.dev/asset/tool-shed-f61f49 (GLB: https://polyfork.dev/cdn/tool-shed-f61f49.glb) | bait sheds by the boathouse, the cliff-top lookout shed, a coal shed |
| 64 | `water-trough-df3ced` | Water Trough | cozy-farm-cc979f | 376 | 1 | https://polyfork.dev/asset/water-trough-df3ced (GLB: https://polyfork.dev/cdn/water-trough-df3ced.glb) | rain trough |
| 65 | `wheelbarrow-0f8406` | Wheelbarrow | cozy-farm-cc979f | 556 | 1 | https://polyfork.dev/asset/wheelbarrow-0f8406 (GLB: https://polyfork.dev/cdn/wheelbarrow-0f8406.glb) | Net Alley wheelbarrow |
| 66 | `wooden-bench-02e2c8` | Wooden Bench | nature-forest-kit-f29d6a | 564 | 3 | https://polyfork.dev/asset/wooden-bench-02e2c8 (GLB: https://polyfork.dev/cdn/wooden-bench-02e2c8.glb) | sea-wall bench, beach bench, lookout bench |
| 67 | `wooden-bench-661da4` | Wooden Bench | japanese-suburban-city-street-baa482 | 374 | 1 | https://polyfork.dev/asset/wooden-bench-661da4 (GLB: https://polyfork.dev/cdn/wooden-bench-661da4.glb) | tavern bench |

Downloaded for evaluation but **not used** (still in `polyfork/`, not in any v3 file): `door-set-single-swing-d50024`, `exterior-wall-1m-solid-eb2bbe`, `interior-door-leaf-a02f28`, `pitched-roof-bay-79ed31`, `plain-wall-segment-143b6d`, `roof-bulkhead-0f0acc`.

Not from Polyfork (hand-built in Blender, see NOTES.md): the land/cliff heightfield, boathouse plank walls, gable infill triangles,
stair landing legs, water-step blocks, sign boards + sign lettering, telephone wires.

## Licence (the same for every asset; unchanged from v1/v2)
API text on each asset: *"Use in commercial projects, no attribution. No redistribution of the files themselves. https://polyfork.dev/licensing"*
- Use in personal and commercial projects (games, films, renders), modify / recolour / remix / combine: **allowed, no attribution required.**
- **No redistribution of the asset files themselves, original or modified, as standalone assets** (marketplaces, packs, file sharing).
  Shipping them *inside* CEC's game is fine.
- Not for training a commercial 3D-asset generator.

What this means for this folder:
- `polyfork/*.glb` are untouched originals kept for provenance - **do not publish them.**
- `harbour-world-v3.blend`, `harbour-world-v3.glb`, `harbour-world-v3-expansion.glb` contain modified Polyfork geometry: fine inside
  CEC's game/film, **do not share them publicly as downloadable asset files.**
- Preview PNGs and any renders/video are ordinary project output and can be published, no credit needed.

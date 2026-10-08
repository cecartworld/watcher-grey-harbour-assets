"""Write SOURCES.md from work/sources_used_v3.json (what the build actually used) + polyfork/meta/<id>.json (public API detail)."""
import json, os
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, '..')
used = json.load(open(os.path.join(R, 'work', 'sources_used_v3.json')))
BECAME = {
 'battery-wall-section-51b723': 'the crenellated harbour SEA WALL along the quay edge (y=-16) with a gap for the pier, plus the east retaining wall down to the beach; stretched, re-tilted, weathered stone',
 'cafe-storefront-unit-443728': 'shells of WAREHOUSE No.3 (stretched to 13x10x8 m), the SHIP CHANDLER and the back-row warehouse; subdivided, twisted, leaned, re-roofed, windows made dead glass',
 'corner-restaurant-unit-d85304': 'shells of the TAVERN and the GREY HARBOUR TIMES office; twisted, leaned, re-roofed',
 'tiled-roof-section-6f1121': 'all the gable roofs (mirrored pairs per 4 m bay), ridge-sagged, as wet slate',
 'beach-hut-fc7649': 'two NET SHEDS on stilts on the shingle beach + a back-row cottage (same sag/stilt reshape as v1\'s storehouse)',
 'tool-shed-f61f49': 'bait sheds by the boathouse, the cliff-top lookout shed, a coal shed',
 'forest-outhouse-e968d1': 'a leaning privy shed at the foot of the cliff stairs',
 'newsstand-6dfd65': 'the BUREAU OF SAND permit kiosk on the plaza edge',
 'market-stall-94937d': 'fish stall on the plaza edge (striped awning greyed to sackcloth)',
 'open-carport-c16151': 'the BOATHOUSE frame over the water (stretched to 12x8 m)',
 'dock-platform-section-b36e7c': 'boathouse walkways (shared mesh) and the cliff-stair landings',
 'mooring-post-2b83a4': 'quay bollards and the boathouse piles',
 'gangplank-572d4e': 'boathouse slipway ramp',
 'pier-rope-railing-616f5d': 'rope rails at the boathouse water door',
 'external-staircase-89f471': 'the three zig-zag flights of the CLIFF STAIRS',
 'area-railing-a771da': 'iron rails on the stair landings',
 'fire-escape-section-0b473a': 'iron gallery/ladder on Warehouse No.3, in Net Alley',
 'roller-shutter-c58b4f': 'Warehouse No.3 loading doors',
 'door-set-single-04e5f0': 'doors of the tavern, Times and back warehouse',
 'glazed-shopfront-screen-ecd5d3': 'chandlery shop windows',
 'shop-awning-f47171': 'chandlery awnings',
 'porch-awning-run-4c0d13': 'tavern and Times porches',
 'hanging-signboard-c10e01': 'TAVERN sign post',
 'hanging-shop-sign-18d2b0': 'chandlery bracket sign (ROPE / NETS / OIL)',
 'public-notice-board-d21c89': 'plaza notice board',
 'flagstone-floor-tile-2a04ea': 'quay-street flagstones (shared mesh, jittered) and the water-step treads',
 'stone-paving-tile-5af0d1': 'pier-head plaza setts (shared, decimated mesh)',
 'boardwalk-plank-tile-678e52': 'shingle-beach boardwalk', 'boardwalk-railing-run-4851f1': 'beach boardwalk rail',
 'log-plank-bridge-a5f74f': 'step bridge from the quay down to the beach',
 'sand-terrain-blob-f6255a': 'grey shingle banks on the beach',
 'sea-stack-369791': 'four sea stacks at the cove mouth (scaled 2-3x, eroded)',
 'rock-spire-13819c': 'rock spires along the cliff foot',
 'large-coastal-boulder-a2cab1': 'boulders on the beach and at the sea-wall foot',
 'large-boulder-a29b99': 'boulders on the cliff top',
 'stone-fence-panel-56d138': 'low stone wall along the cliff-top lookout',
 'timber-utility-pole-a93693': 'TELEPHONE POLES carrying the line from the cliff top down to the pier head (ties to the TELEPHONE booth lore)',
 'lamp-post-c9e409': 'UNLIT street lamps (glass made dead dark glass, no emission)',
 'dock-lantern-post-5e58a4': 'two UNLIT lanterns flanking the pier head (the one lit lantern stays v2\'s on the pier)',
 'lantern-post-f47665': 'UNLIT lantern posts at the stair foot, beach boardwalk and boathouse',
 'blackout-lamp-post-3af3ca': 'UNLIT lamps on the cliff-top lookout',
 'drying-net-rack-93ec3b': 'net racks on the quay and beach (net greyed to twine)',
 'camouflage-net-canopy-ce6249': 'hung fishing nets over frames (camo colours stripped to grey twine)',
 'dive-marker-buoy-21beb7': 'harbour buoys + one leaning outside the chandlery',
 'admiralty-anchor-bd6882': 'anchor on the plaza edge (red stripped to iron)',
 'sailboat-3ee283': 'three rowboats (mast/sail cut away, x14-15) and a moored sloop (x25)',
 'barrel-8d63c4': 'barrels', 'barrel-aadc94': 'barrels / rain barrel', 'cargo-crate-9afc44': 'cargo crates', 'cargo-sack-3cd3ab': 'sacks',
 'timber-crate-ba0739': 'crates', 'freight-crate-and-sack-f49cbb': 'warehouse-front freight stack', 'firewood-stack-810f49': 'tavern firewood',
 'wheelbarrow-0f8406': 'Net Alley wheelbarrow', 'water-trough-df3ced': 'rain trough', 'stone-water-trough-aeabaa': 'stone trough by the Times',
 'sidewalk-cellar-hatch-c717a8': 'cellar hatch in Net Alley', 'wooden-bench-02e2c8': 'sea-wall bench, beach bench, lookout bench',
 'wooden-bench-661da4': 'tavern bench', 'driftwood-log-90340b': 'driftwood', 'fallen-log-1685fb': 'beach log seat',
 'dead-tree-6795fa': 'dead trees on the beach and cliff top', 'bottle-ca0f79': 'a second message bottle at the waterline',
 'beach-grass-tuft-0e699f': 'grey-green grass tufts', 'cattail-reed-6abbb3': 'reeds', 'moss-patch-3ecaf4': 'moss at wall bases',
 'jolly-roger-pole-803c5a': 'cliff-top flagpole with a dark tattered flag',
}
rows = []
for i, (aid, objs) in enumerate(sorted(used.items()), 1):
    m = json.load(open(os.path.join(R, 'polyfork', 'meta', aid + '.json')))
    assert m.get('free') is True, aid
    kit = m.get('kit') or '(no kit)'
    rows.append('| %d | `%s` | %s | %s | %s | %d | https://polyfork.dev/asset/%s (GLB: https://polyfork.dev/cdn/%s.glb) | %s |' % (
        i, aid, m.get('title', ''), kit, m.get('triangles'), len(objs), aid, aid, BECAME.get(aid, '')))
unused = sorted(f[:-4] for f in os.listdir(os.path.join(R, 'polyfork')) if f.endswith('.glb') and f[:-4] not in used)
open(os.path.join(R, 'SOURCES.md'), 'w').write(f"""# Polyfork sources - Grey Harbour world v3 (expansion)

All {len(rows)} assets below are **FREE** Polyfork assets (`"free": true, "plan": "free"` in each detail JSON, copies in
`polyfork/meta/<id>.json`). They were found with the public keyless catalogue API (`GET https://polyfork.dev/api/assets?free=1&page=N`,
`GET /api/kits/...`, `GET /api/assets/<id>`) and downloaded on 30 Sep 2026 from the public `/cdn/<id>.glb` route - exactly how
v1/v2 fetched theirs (see `../polyfork-harbour/SOURCES.md`). **No account, API key, payment, browser login or paid ("pro") asset was used.**
Hero thumbnails are in `polyfork/renders/`. This table is generated from what the build script actually instanced
(`work/sources_used_v3.json`, written by `scripts/build_world_v3.py`) by `scripts/make_sources_md.py`.

The v2 set inside the v3 files (pier, its 11 Polyfork props, galleon, lighthouse, telephone booth, RETURN WHEN READY crate, Pier Thing)
is unchanged; its sources stay listed in `../polyfork-harbour/SOURCES.md`.

| # | Asset id | Name | Kit | Tris (orig) | Instances | Page / original GLB | What it became |
|---|---|---|---|---|---|---|---|
""" + '\n'.join(rows) + f"""

Downloaded for evaluation but **not used** (still in `polyfork/`, not in any v3 file): {', '.join('`%s`' % u for u in unused)}.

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
""")
print('SOURCES rows', len(rows), 'unused', unused)

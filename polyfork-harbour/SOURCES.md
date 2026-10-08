# Polyfork sources (all FREE, fetched without an account or key)

Everything was found through the public, keyless catalogue API (`GET https://polyfork.dev/api/assets?free=1&q=...`, `GET /api/kits/{id}`, `GET /api/assets/{id}`) and downloaded from the public `/cdn/{id}.glb` route on 30 Sep 2026. No `/dl/` route, key, account, payment or browser was used. Every asset below reports `"free": true, "plan": "free"` in its detail JSON (copies in `polyfork/meta/`). The hero renders in `polyfork/renders/` come from each asset's public `renders/hero.png`.

| # | Asset id | Name | Kit | Tris | Real size (m, x·y·z, Y up) | Original GLB | Page | Used in the set as |
|---|---|---|---|---|---|---|---|---|
| 1 | `mooring-post-2b83a4` | Mooring Post | pirate-cove-2ebea4 | 508 | 0.66 × 1.10 × 0.63 | `polyfork/mooring-post-2b83a4.glb` (https://polyfork.dev/cdn/mooring-post-2b83a4.glb) | https://polyfork.dev/asset/mooring-post-2b83a4 | PF_MooringPost_FG, PF_MooringPost_MG |
| 2 | `barrel-8d63c4` | Barrel | pirate-cove-2ebea4 | 552 | 0.67 × 0.90 × 0.67 | `polyfork/barrel-8d63c4.glb` (https://polyfork.dev/cdn/barrel-8d63c4.glb) | https://polyfork.dev/asset/barrel-8d63c4 | PF_Barrel_A/B/C |
| 3 | `cargo-crate-9afc44` | Cargo Crate | pirate-cove-2ebea4 | 536 | 0.80 × 0.80 × 0.80 | `polyfork/cargo-crate-9afc44.glb` (https://polyfork.dev/cdn/cargo-crate-9afc44.glb) | https://polyfork.dev/asset/cargo-crate-9afc44 | PF_Crate_Hero, PF_Crate_Stack, PF_Crate_Lean |
| 4 | `cargo-sack-3cd3ab` | Cargo Sack | pirate-cove-2ebea4 | 444 | 0.38 × 0.70 × 0.39 | `polyfork/cargo-sack-3cd3ab.glb` (https://polyfork.dev/cdn/cargo-sack-3cd3ab.glb) | https://polyfork.dev/asset/cargo-sack-3cd3ab | PF_Sack_A/B |
| 5 | `dock-lantern-post-5e58a4` | Dock Lantern Post | pirate-cove-2ebea4 | 246 | 0.51 × 2.60 × 0.94 | `polyfork/dock-lantern-post-5e58a4.glb` (https://polyfork.dev/cdn/dock-lantern-post-5e58a4.glb) | https://polyfork.dev/asset/dock-lantern-post-5e58a4 | PF_LanternPost (the lit one) + PF_LanternPost_Dead0-2 |
| 6 | `drying-net-rack-93ec3b` | Drying Net Rack | pirate-cove-2ebea4 | 576 | 2.20 × 1.66 × 0.82 | `polyfork/drying-net-rack-93ec3b.glb` (https://polyfork.dev/cdn/drying-net-rack-93ec3b.glb) | https://polyfork.dev/asset/drying-net-rack-93ec3b | PF_NetRack |
| 7 | `bottle-ca0f79` | Bottle | (no kit) | 180 | 0.08 × 0.28 × 0.09 | `polyfork/bottle-ca0f79.glb` (https://polyfork.dev/cdn/bottle-ca0f79.glb) | https://polyfork.dev/asset/bottle-ca0f79 | PF_MessageBottle |
| 8 | `sailboat-3ee283` | Sailboat | (no kit) | 122 | 0.24 × 0.30 × 0.09 | `polyfork/sailboat-3ee283.glb` (https://polyfork.dev/cdn/sailboat-3ee283.glb) | https://polyfork.dev/asset/sailboat-3ee283 | PF_Sloop_A/B |
| 9 | `dive-marker-buoy-21beb7` | Dive Marker Buoy | coral-reef-a7128a | 514 | 0.34 × 3.00 × 0.38 | `polyfork/dive-marker-buoy-21beb7.glb` (https://polyfork.dev/cdn/dive-marker-buoy-21beb7.glb) | https://polyfork.dev/asset/dive-marker-buoy-21beb7 | PF_Buoy |
| 10 | `beach-hut-fc7649` | Beach Hut | coast-and-boardwalk-d883fd | 652 | 4.00 × 4.93 × 4.91 | `polyfork/beach-hut-fc7649.glb` (https://polyfork.dev/cdn/beach-hut-fc7649.glb) | https://polyfork.dev/asset/beach-hut-fc7649 | PF_Storehouse |
| 11 | `sea-stack-369791` | Sea Stack | pirate-cove-2ebea4 | 571 | 1.80 × 4.50 × 1.78 | `polyfork/sea-stack-369791.glb` (https://polyfork.dev/cdn/sea-stack-369791.glb) | https://polyfork.dev/asset/sea-stack-369791 | PF_Headland |

Shared kit: 7 of the 11 come from the **Pirate Cove** kit (`pirate-cove-2ebea4`), which shares one palette and one metre scale. The others fill gaps it doesn't cover with free parts: the buoy (Coral Reef), the storehouse (Coast & Boardwalk), and the bottle and sailboat (no kit). No free boat, lighthouse, telephone booth, gull or galleon exists in the catalogue. A `lighthouse` search returned `coverage: none`, and the only free boat is the 24 cm toy sailboat, which is scaled ×27 here. Those landmarks were modelled in Blender (see NOTES.md).

## Licence (identical for every asset)

API text on each asset: *"Use in commercial projects, no attribution. No redistribution of the files themselves. https://polyfork.dev/licensing"*

From https://polyfork.dev/licensing (last updated August 2026):
- You may use the assets in personal and commercial projects (games, apps, videos, client work), and modify, recolour, remix, combine and animate them. **No attribution is required.**
- You may **not** resell or redistribute the asset files themselves, *original or modified*, as standalone assets (marketplaces, asset packs, template libraries, file sharing). *"Your game can ship the models inside it; the files as standalone assets stay here."*
- You may not use them to build or train a commercial 3D-asset generator.

What this means for this folder:
- `polyfork/*.glb` are the untouched originals, kept for provenance. Don't publish them.
- `harbour-set.glb` and `harbour-set.blend` contain modified Polyfork geometry. They're fine inside CEC's own game, film or renders, but **don't share them publicly as downloadable asset files**.
- The rendered video and stills are ordinary project output and can be published freely, with no credit needed. (The CMU mocap credit from `../rig-walk/NOTES.md` still applies to the walk.)

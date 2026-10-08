# The Watcher of Grey Harbour - world v3: the harbour town

v3 grows the v2 pier set into a foggy, slightly crooked old harbour town. The town sits at the pier's landward end, where the pier
used to stop in open water. It is kitbashed from **67 FREE Polyfork assets**: shells, roofs, walls, stairs, lamps, nets, boats and
props, all reshaped in Blender. The ground, cliff and a few joining pieces are hand-built. Everything ran headless on the CPU box
(Blender 4.5.14 LTS, `nice -n 15`, 1–2 threads). No account, key, payment or paid asset was used, and nothing was uploaded or published.

## Deliverables (this folder)
| File | What |
|---|---|
| `harbour-world-v3.blend` | The full v2 scene, unchanged (Watcher + walk, Pier Thing, fog, lights, ShotCam, ink compositor), plus the new `Expansion` collection and 3 preview cameras (`EXP_PreviewCams`). Compressed, images packed. The scene camera is still `ShotCam`, so `blender -b harbour-world-v3.blend -a` renders the v2 shot (to `work/frames_v3/`). |
| `harbour-world-v3.glb` | Game set: the v2 set (Harbour + SetDressing + Landmarks, the same 72 meshes as `harbour-set.glb`) **plus** the expansion. 483 meshes, **437,047 tris** |
| `harbour-world-v3-expansion.glb` | **New parts only**, in the same coordinate frame, for dropping in next to the existing `harbour-set.glb`. 411 meshes, **262,872 tris** |
| `preview-v3-wide-establishing.png` | 960×540: pier, galleon-side water, town, cliff and stairs, from high over the harbour |
| `preview-v3-street-level.png` | 960×540: eye height (1.65 m) on the quay street, looking past the chandlery to the tavern gable and warehouse |
| `preview-v3-from-water.png` | 960×540: low over the water in the east cove, looking at the net shed, sea wall, Times, telephone line and pier root |
| `SOURCES.md` | Every Polyfork asset used (id, name, kit, tris, instance count, URL, what it became) and the licence terms |
| `scripts/` | All the Blender Python, plus `run_all.sh` (see "Re-running") |
| `polyfork/` | The original GLBs (untouched), `meta/` (API JSON) and `renders/` (thumbnails). **Do not publish.** |
| `refs/` | `ref-sheet.jpg` and the video stills pulled with ffmpeg (see below) |
| `work/` | Logs, inspection dumps, `verify_v3.json`, `sources_used_v3.json`, test renders (`work/test/`) |

## References used
- `../polyfork-harbour/NOTES.md` + `SOURCES.md` + `scripts/`: the v1/v2 method, reused directly.
  - `gh_lib.py` uses the same `pf_mat` recipe (Polyfork COLOR_0 → desaturate/darken → cool tint → grime → wet base) and the same `weather` wear pass.
  - `export_v3.py` is `export_set.py` with the collection list as an argument.
- The world bible (`../notes/WORLD-BIBLE-SUMMARY.md`) gave the canon place names used on the signs: a **tavern**, the **Grey Harbour Times**, and the **Bureau of Sand** (whose crab clerks issue permits and fees). It also gave the telephone motif (the poles carry a line to the pier head) and message bottles (a second bottle sits at the waterline). The neon Grey Harbour Arcade was left out on purpose: its neon would break the one-warm-light rule.
- Mood references are the stills in `refs/`: `ref-sheet.jpg` plus ffmpeg stills from CEC's `imagine-A1-pier-dusk`, `A2-fog-galleon`, `B2-bench-gulls`, `C2-phone-booth`, `E2-pier-follow` and `Boatman_rowing_toward_shore` videos (in `/home/box/Downloads`). The main ideas taken from them are stilted waterside sheds, a tall gabled row by the pier, and a bench facing the sea. The Flow images `../flow-images/03-easel-sailboats.jpeg` and `09-fog-galleon.jpeg` are in the same style family.
- "CEC's pier drawing": I could not find a file with that name. I used `../pier-pirate/watcher-reference.jpg` (CEC's crosshatched Watcher drawing) as the ink-style reference, the same one v2 used. **UNKNOWN:** whether a separate pier drawing exists somewhere.

## Layout
Same frame as v2 (Blender Z up, metres): the pier runs x −1.4…1.4, y −16…46, deck top z = 0, water z = −1.7, and the sea is +Y.
The town lies at y < −16.

| Zone | Where | Built from |
|---|---|---|
| **Sea wall** | Along y = −16 from x −66 to +18.5, top ≈ +0.85 (crenellated parapet). Gaps for the pier (x ±2.2), the water steps (x −8.4…−4.8) and the boathouse | 17 Battery Wall Sections, plus 4 more as the retaining wall down to the beach at x = 18.5 |
| **Quay street** | y −17.5…−25.5, x −36…18 | 108 jittered flagstone tiles, bollards every ~7 m, unlit street lamps, crates, barrels, net racks |
| **Pier-head plaza** | x −6…6, y −17…−34, directly on the pier axis | Stone setts. **Centre left open.** On the edge: fish stall (W), Bureau of Sand kiosk (E), anchor, notice board, a sea-wall bench, two unlit lanterns flanking the pier gap |
| **Water steps** | x −8.4…−4.8, six steps from y −16 out to −12.7, down to z −1.9 | Stone blocks + flagstone treads. A rowboat is tied off the bottom step |
| **Town row** (fronts face the sea) | Warehouse No.3 x −34…−21 (gable to the sea, 13 × 10 × 8 m) · Net Alley x −21…−18.5 · Tavern x −18.5…−9.5 · Stair Alley x −9.5…−5 · Ship Chandler x −5…5 at the back of the plaza (front y −34) · Grey Harbour Times x 8.5…17.5 (gable to the sea) | Cafe Storefront / Corner Restaurant shells, stretched, twisted 1.5–3°, leaned 0.6–1.8 %. Tiled-roof-section gables with sagging ridges. Shutters, doors, porches, awnings, shop windows, signs, and a fire escape in Net Alley |
| **Back row** | Back warehouse (x −28.5…−19.5, 9.5 m tall, against the cliff), cottage (12, −39), coal shed, privy at the stair foot | Cafe shell, beach hut, tool shed, outhouse |
| **Cliff** | Foot at y ≈ −44 (pushed back to −47 at the stairs), top z ≈ 13. It curves out to the sea at both ends to close the cove | Hand-sculpted heightfield (noise-displaced face), with Polyfork rock spires at the foot and 4 sea stacks at the cove mouth |
| **Cliff stairs** | Three zig-zag iron flights (x −12…−8, z 0→4→8→12) with timber landings, and a top bridge onto the cliff top at (−7, −50) | External Staircase ×3, Dock Platform landings, area railings |
| **Cliff-top lookout** | x −6…14, y −50…−57 | Lookout shed, low stone wall, bench facing the sea, flagpole with a dark tattered flag, dead tree, 2 unlit lamps, top of the telephone line |
| **Boathouse** | Over the water, x −46…−38, y −16…−4 | Carport frame stretched to 12 × 8 m on mooring-post piles. Dock-platform walkways, hand-cut plank walls with missing boards, slate gable roof, a rowboat inside, gangplank slipway, BOATHOUSE sign. Bait sheds and hung nets on the quay behind it |
| **Shingle-beach nook** (east) | x 18.5…45, shingle slope from z 0 down into the water (waterline y ≈ −18.4) | 2 net sheds on stilts, boardwalk + step bridge, net racks, hung net, beached rowboat, driftwood, log seat, boulders, bench, dead tree, message bottle, reeds |
| **Telephone line** | Cliff top (−9, −53) → stair alley (−3, −40.6) → pier head (−4.4, −18.9) | 3 Timber Utility Poles and sagging wires. It stops at the pier head: a wire to the booth would show in the v2 ShotCam frame |
| **Harbour water** | Moored sloop (−27, −11), 3 buoys | Reshaped toy sailboat, dive marker buoys |

### Open space reserved for future characters
1. **Pier-head plaza centre**: about a 5 m radius around (0, −24, 0). Nothing stands in it; the stalls and kiosk are on the edges.
2. **Stair Alley**: x −9.5…−5, y −28…−42. A clear corridor from the plaza to the foot of the cliff stairs.
3. **Net Alley**: x −21…−18.5. A narrow dark slot under the fire escape, with only a cellar hatch and a wheelbarrow in it.
4. **Water steps**: x −8.4…−4.8, y −16…−12.7, down at the waterline below the sea wall.
5. **Shingle-beach waterline**: x 22…34, y −17…−21, between the net sheds and the sea.
6. **Boathouse interior**: the walkways and water channel at x −44…−40, y −15…−5.
7. **Cliff-top lookout**: around (0, −53, 13), behind the bench, looking out over the whole harbour.
8. The **stair landings** at z 4, 8 and 12 work as small stages.

## How it attaches to the pier (origin/scale check)
- `build_world_v3.py` opens `harbour-set-v2.blend` and **never transforms an existing object**. The quay surface (flagstones at about z −0.04…0.01) butts against the pier deck's end face at y = −16. Two flagstones bridge the deck-to-quay joint, and the sea wall leaves a 4.4 m gap the pier runs through.
- **Verified** (`scripts/verify_v3.py` → `work/verify_v3.json`):
  - Re-importing v2's `harbour-set.glb` and `harbour-world-v3.glb` in empty scenes, **all 72 v2 meshes are present in v3 with identical vertex counts**.
  - The **maximum world bounding-box difference over all 72 is 0.0 m**. For example, `GH_PierDeck` is (−1.3935, −16.0, −0.27)…(1.3923, 46.0007, 0.003) in both.
  - Same exporter settings (`export_yup=True`, frame 1, transforms baked). So v3 has the same origin and scale and should drop straight in where `harbour-set.glb` was. `harbour-world-v3-expansion.glb` uses the same frame, so it should line up when placed at the same node transform as `harbour-set.glb`.
- **Also verified:** the v2 hero shot is unchanged. ShotCam frame 132 rendered from the v2 blend and from the v3 blend (270×480, 4 samples) differ by **0.0** in every pixel (`work/test/shot_v2_f132.png` vs `shot_v3_f132.png`). The town is behind that camera and casts nothing into the frame.
- **NOT verified:** I did not load either GLB in Godot. `godot-pier/` was not touched or read. The drop-in claim rests on the Blender re-import check above.

## Triangle counts (measured on the re-imported GLBs)
| | Meshes | Triangles |
|---|---|---|
| **New parts** (`harbour-world-v3-expansion.glb`, = `Expansion` collection) | 411 | **262,872** (under the ~300k budget) |
| v2 set part (unchanged, not decimated, by the "don't modify v2" rule) | 72 | 174,175 |
| **Whole `harbour-world-v3.glb`** | 483 | **437,047** |

The new parts by collection:

| Collection | Triangles |
|---|---|
| Props | 65,051 |
| Buildings (shells + roofs + facade parts) | 56,261 |
| Cliff (rocks + stairs) | 38,434 |
| Ground (heightfield ~9k + 116 flagstones + 24 setts + shingle) | 30,460 |
| Sea wall + water steps | 23,999 |
| Boathouse | 21,479 |
| Signs | 16,396 |
| Lamps | 10,792 |

Every piece is collapse-decimated to a per-asset cap after the wear pass: building shells 2.6k, roofs 2.2–2.6k, sea stacks 2.2–3.2k, props 0.5–0.9k. Repeated tiles, dock planks and piles share one mesh in the .blend; the GLB exporter writes each instance out.

The .blend also holds the Watcher (~71k) and the Pier Thing (~149k), which are in neither GLB, as in v2.

## Art-rule compliance
- **Fog:** the scene keeps v2's world volume (density 0.034, slate colour) and ground mist unchanged.
  - The **wide establishing preview is rendered with the density lowered to 0.012** (and the ink fade distance stretched from 40 to 110 m) so a town 60–90 m from the lens reads at all.
  - The street preview uses the true 0.034 with the stock ink settings. The water preview uses 0.020 / 70 m.
  - These overrides exist only inside `render_preview.py`; the saved .blend keeps 0.034 / 40 m.
- **Exactly one warm light:** the scene's lights are BoothBulb (cold), DuskBacklight (cold sun), EyeLight (cold), SkyFill (cold) and **LanternLight, the only warm one** (v2's pier lantern). **No light was added.**
  - `check_v3.py` found **0 emissive materials in the Expansion**.
  - Every new lamp (5 street lamps, 2 dock lanterns at the pier head, 3 lantern posts, 2 blackout lamps) has its glass faces set to `GH_DeadGlass` (dark, cold, not emissive).
  - Window glass uses the same material.
- **Palette:** all new materials use the v2 recipe with saturation 0.06–0.25, cool tints and grime, so everything sits in cold greys.
  - The anchor's red, the market stall's stripes and the camouflage-net greens were stripped to grey.
  - The remaining low chroma is grey-green moss and grass and v2's faded-rust buoy colour, reused on the new buoys.
- **Ink:** the v2 compositor (Sobel on normal + inverse-depth, multiplied in) is reused untouched and renders the new town in the same line style. There is no new stylisation.
- **Lore props kept:** galleon, lighthouse, vine-covered TELEPHONE booth, RETURN WHEN READY crate, lit lantern, Pier Thing. All are untouched and verified identical in the GLB comparison (the Pier Thing is .blend only, as in v2).
- **Crooked old town:**
  - Every shell is twisted 1.5–3° and sheared into a lean.
  - Ridges sag 0.25–0.45 m.
  - Sheds lean 2–3°.
  - Walls and tiles get random tilt and height jitter.
  - The boathouse is missing boards and has ragged plank tops.
  - The lamps and telephone poles are bent.

## Known issues / honest flaws
1. **Modern bones.** Polyfork has no *free* warehouse, cottage or harbour building (Dock Warehouse, Fisherman Shack, Cove Tavern and Boat Shed in Pirate Cove are all Pro). The four main buildings are reshaped **Modern Restaurant Cafe** shells. In fog with gable roofs they read as an old harbour row, but up close the ground-floor glazing band and flat cornices still look modern-ish.
2. **Paving ink noise.** The 2 m flagstone tile edges make dashed ink lines across the street at eye level (visible in the street preview). Fixes: merge the tiles into one mesh, or raise the normal-Sobel threshold for the ground.
3. **Small signs.** At 960 px only WAREHOUSE No.3 and GREY HARBOUR TIMES are roughly legible. TAVERN, BUREAU OF SAND and the chandler's sign are small. The letters are real text meshes (16k tris); baking them to a texture would be cheaper.
4. **Previews are dark and low contrast**: the town is lit only by the cold sun and fog. That is on-mood, but the midground is flat. The wide preview has a small bright speck on the water in the centre (probably a highlight from the lantern or lighthouse). **Not investigated.**
5. **Not inspected close up (UNVERIFIED):**
   - the fire-escape fit on the warehouse wall
   - the fit of the stair top bridge onto the cliff
   - interpenetration between props and walls
   - the underside of the boathouse

   All look right at preview distance only.
6. **Shells are closed**: no interiors, and doors don't open. There are no collision meshes or LODs; Godot will need simple colliders, e.g. boxes for the buildings and the heightfield for the ground.
7. **The GLB is static**, as in v2: no water, fog, mist, lights or animation. Heightfield faces fully below z −2.6 were deleted, so there is no seabed under open water.
8. **The v2 part of the GLB is still 174k tris** (it was never decimated). Decimating it would mean changing v2's geometry, which the task forbade.
9. Six downloaded Polyfork assets turned out to be unused (listed in SOURCES.md). They are not in any v3 file.
10. **Process note:**
    - The first session ended after the build/save (≈20:16 PT, 30 Sep).
    - This session (≈06:26–06:45 PT, 1 Oct) re-opened the blend and checked it: it loaded cleanly, with 0 meshes missing materials and 0 pf-materials without a colour attribute.
    - It re-aimed the wide camera (the first aim put the galleon across half the frame) and saved.
    - It then exported, verified, rendered, and wrote the docs.
    - `../polyfork-harbour/`'s directory mtime reads 21:31 PT 30 Sep, after my first session ended, and was not caused by this work. No file in it is newer than its NOTES.md; I only read from it.

## Re-running
`scripts/run_all.sh` runs the whole pipeline (estimated ~6 min on this box; not timed as a single run). It reads v2 read-only and writes only into this folder. The steps are:

| Step | Command | What it does |
|---|---|---|
| 1 | `blender -b ../polyfork-harbour/harbour-set-v2.blend -t 2 -P scripts/build_world_v3.py -- $PWD/harbour-world-v3.blend` | Builds the town (~70 s) and writes `work/sources_used_v3.json`. It refuses to write into `polyfork-harbour` |
| 2 | `blender -b harbour-world-v3.blend -P scripts/check_v3.py` | Open-check: collections, tris, materials, lights, emissive |
| 3 | `blender -b harbour-world-v3.blend -P scripts/export_v3.py -- out.glb Harbour,SetDressing,Landmarks,Expansion` | Writes the whole-world GLB. Pass `Expansion` alone for the new-parts GLB |
| 4 | `blender -b -P scripts/verify_v3.py -- ../polyfork-harbour/harbour-set.glb harbour-world-v3.glb harbour-world-v3-expansion.glb work/verify_v3.json` | Triangle counts plus the origin/scale check against v2 |
| 5 | `blender -b harbour-world-v3.blend -P scripts/render_preview.py -- <PreviewCam_Wide/Street/Water> out.png [fog] [w] [h] [samples] [frame] [ink_far]` | One preview. Each took 15–45 s at 960×540 with 12 TAA samples, ~3.2 GB peak RAM |
| 6 | `python3 scripts/make_sources_md.py` | Regenerates the SOURCES.md table |

Other scripts:
- `set_preview_cams.py` re-aims the preview cameras in an existing blend.
- `inspect_pf.py` / `inspect_v2.py` produced the asset and scene dumps in `work/`.
- `gh_lib.py` holds the shared helpers.

Blender is `/workspace/tools/blender/current/blender`.

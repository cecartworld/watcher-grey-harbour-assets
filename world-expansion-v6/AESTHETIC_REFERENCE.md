# The Watcher of Grey Harbour: aesthetic reference for v6

## Where the references are
- **Google Drive**, folder **"The Watcher of Grey Harbour"** (id `1Qd3OY36F9vUlwhC-Cq90VJUsB0d5nved`, owner cecartworld@gmail.com).
  - It holds several hundred files: about 90 short Sora clips of 9–10 s in portrait 352×640 (one per poem title), longer videos, covers, character sheets and a village map.
  - Nothing by that name exists on the box. The only local references are older YouTube-episode frame sheets in `godot-pier/docs/reference/`.
- **Downloaded (read-only) into `reference/drive/`**:
  - 16 shorts: Under_The_Pier, The_Dock_Feels, Creak_Of_The_Boards, Feathered_Pilgrim, Glass_Leviathan, No_Ordinary_Hull, That_Little_Fortress, Ebb_and_Flow, Tired_Telagrapher, Their_Stories, Warm_Cup, Sky_Ships, Against_The_Drizzle, Salt_and_Wind, Belong_To_The_Sea, Thats_No_Boat.
  - Longer videos: `watcher-pier-walk.mp4`, `teaser-720p.mp4`, `Empty-Oar.mp4`, `Sea_Monster.mp4`.
  - 11 stills: Arcade_front, Wave_on_Pier(2), Watcher_walks, Watcher_straight_on, FTF covers, BW_page_Claw, No_Seagull, Village_Map, Grandpa_Hank_Augusta, Pirate_Ships_in_back.
  - Nothing on Drive was changed.
- **Frames**: `reference/frames/<clip>/fNN.jpg`, one every 1.5 s (every 2 s for clips over 30 s).
- **Contact sheets** in `reference/sheets/`:
  - `contact-shorts-a.jpg` and `contact-shorts-b.jpg`
  - `contact-Empty-Oar.jpg`, `contact-teaser-720p.jpg`, `contact-Sea_Monster.jpg`, `contact-watcher-pier-walk.jpg`
  - `contact-stills.jpg`
  - `palette-swatches.png`
- **Tools**: `reference/make_sheets.py`, `reference/palette.py`, and `reference/palette.json` (k-means palette per style family).

## What they show

### Three style families
1. **Sora shorts (most common, and the target)**: a clean graphic-novel cel look.
   - Bold black outlines and flat 2–3-tone fills.
   - Line hatching and cross-hatching in the shadows.
   - Light paper grain.
2. **Empty-Oar**: a pale blue-grey ink wash. The fog is #afc1cd / #8ea0ad and a lighthouse stands in the mist.
3. **Teaser and pier-walk**: dark, desaturated, painterly fog with a single warm lantern.

### Palette
- Cool blue-greys with about 24% near-black ink (palette clusters in `palette.json`).
- Sampled screen colours:

| Area | Colour |
|---|---|
| Sky | #999aa5–#a6abb0 |
| Sea | #42484f (dark slate) |
| Deck planks | #2f292d / #221d20 (very dark mauve-brown) |
| Sand | #584d5b / #525159 (mauve-grey) |
| Watcher's coat | #5e5e5e |
| Arcade boards | #434846 |

- Warm colour appears only in lanterns, gull beaks and the odd window.

### Lighting and fog
- Overcast and shadowless, with soft cumulus banks above the horizon.
- The fog fades distance toward a pale lavender-grey, but the sky stays visible: it is never a solid grey wall.

### Line and ink
- Heavy contour lines with thinner interior lines.
- Ink is darker and thicker in the foreground and lighter in the distance.

### Texture
- Paper grain throughout.
- Parallel hatching in darks and cross-hatching in the deepest darks.

### Sea and sky
- Dark slate water with pale horizontal ripple strokes.
- White foam lines along the beach.

### Architecture
- Weathered, dark board-and-batten timber.
- **Timber plank canopies on posts or brackets** (Arcade_front).
- Rope rails on bollards, rope-wrapped posts, and gulls perched along the rooflines.
- Food scraps on the deck (popcorn in Arcade_front).

### Characters
- **The Watcher**:
  - Tall and lean, with a long face, a big nose and a knit watch cap.
  - A long greatcoat with wide lapels. It is mid-to-light grey in most references (dark in the teaser).
- Townsfolk are elongated and drawn in readable mid-tones, never as black silhouettes.

### Gulls
- Big white birds with grey mantle and wings, black wingtips and yellow beaks.
- Often perched on posts and rails, or landing with wings flared (Ebb_and_Flow, Feathered_Pilgrim).

### Sea creatures
- Huge dark slate forms in the mist (Glass_Leviathan, Sea_Monster, Salt_and_Wind).

## v5 mismatches, and what v6 changed
Each row lists the v5 mismatch, then the v6 fix and how it was done.

| v5 mismatch | v6 fix (`scripts/look_v6.py`, applied by `apply_look_v6.py`) |
|---|---|
| Nearly monochrome flat mid-grey | **Palette**: saturation back up from 0.5 to 0.72, plus per-family multiply tints (wood mauve-brown, stone cool, sand mauve). Deck, booth and posts are darker mauve. Gulls are white 0.66 / wing 0.3 / beak amber. |
| Fog hid the sky; no clouds | **World volume density 0.** EEVEE 4.2+ applies the world volume to infinity, which hid the sky and starved the lighting. Replaced by: a sky ramp (dark at the horizon, then lavender-grey, then cooler overhead); noise cumulus banks above the horizon; and a **compositor depth fog** `f = min(1 − exp(−0.0065·d), 0.9)` (the sky gets 0.2) toward (0.30, 0.31, 0.36). |
| Thin, faint ink | **Ink**: stronger edge maps (Map Range 0.7..1.8 and 0.009..0.03), strength 0.92, 1 px dilate, and a depth fade (full near, 0.35 far). |
| No hatching or grain | **Hatching** multiplied into luminance below 0.075, **cross-hatching** below 0.026, and a **paper grain** overlay at 0.35. These are packed images in `textures/`. |
| Grey water | **HarbourWater**: dark slate (0.028, 0.042, 0.062) with pale stretched-noise ripple strokes. Roughness 0.32, specular 0.22. |
| Townsfolk rendered as black silhouettes | Cloth value ×2.1 (×2.6 when very dark), capped at 0.55. **Matte cloth**: specular ×0.5, roughness ≥ 0.8. AgX "High Contrast" look at exposure 0.3. |
| Mirrored CHANDLER and TIMES signs | Sign text meshes fixed: `EXP_SignText_Chand`, `_Chand_s`, `_Times`. |
| Modern 3-bay canvas awning on the tavern | Replaced by the **bracketed timber plank canopy** `V6_TavernCanopy` (Arcade_front style). |
| No gulls on the ground, no sea life | `seagull_v6.glb` with landing, idle, hop and peck behaviour; food scraps; `whale_v6.glb` (see NOTES.md). |

## Still not matched
- **Proportions**: the townsfolk still use the v5 MPFB proportions and skeletons. The references are more elongated (longer faces, legs and coats).
- **The look lives only in Blender.** Ink, depth fog, hatching, cross-hatch and grain are compositor nodes, so Godot needs its own post shader to match (see NOTES.md).
- **Gull folded wings** are low-poly and a little jagged at close range. In flight against the sky, gulls read as dark silhouettes, while the references show white undersides.
- Some of the Sora shorts' lavender sky tint is lost in the darker parts of the frame.

## Comparison sheets (reference | v6), in `compare/`
- `compare-street.jpg`: Arcade_front vs PreviewCam_Street vs the tavern canopy.
- `compare-pier.jpg`: The_Dock_Feels and Ebb_and_Flow vs the pier-deck gulls render and PreviewCam_Water.
- `compare-beach.jpg`: That_Little_Fortress and Empty-Oar vs PreviewCam_BeachBooth.
- `compare-townsfolk.jpg`: Feathered_Pilgrim and Watcher_walks vs the townsfolk chat close-up.
- `compare-sea-whale.jpg`: Salt_and_Wind vs the distant whale and the flying gulls.
- `compare-v5-vs-v6.jpg`: v5 vs v6 with the same camera (PreviewCam_V5Chat).

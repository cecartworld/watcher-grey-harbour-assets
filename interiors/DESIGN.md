# Grey Harbour walk-in interiors: design (Phase 1)

Owner: Watcher (design). Geometry: Ops (Blender → GLB). Music: Cornelius. Written 2 Oct 2026 (PT).
Game: `godot-pier/` (Godot 4.7.2, **Compatibility renderer** on desktop and mobile, comic-ink post shader `ink_post.gdshader`,
town shader `town_period.gdshader`). Targets Steam, iOS, Android. Everything here must be commercial-safe (own Blender work, CC0, or
Polyfork baked into the game only).

References: `refs/` (see `refs/README.md`; labelled contact sheets in each folder).
GLB drop folder for Ops: `glb/`.

**Coordinates:** Godot metres, y up, the sea is −Z, the town and cliff are +Z (Blender (x, y, z) → Godot (x, z, −y)).
**Door positions come from the v5 exterior** (`world-expansion-v5-townsfolk/harbour-world-v5*.glb`, the v4 front builder
`world-expansion-v4/scripts/v4_step2_fronts.py`, and `GH_COL_*` shells). The v6 colliders (`world-expansion-v6/harbour-world-v6-colliders.glb`,
as of 2 Oct) have the same shells to the centimetre, but v6 is still in progress and may move a front slightly: **re-read the door after v6
and move the `INT_*_DoorIn` / `SpawnOut` empties with it.**

---

## 0. Shared rules (all three interiors)

### 0.1 Entry and exit tech: recommendation
| Option | For | Against |
|---|---|---|
| A. Seamless open-door interior in the same scene (room built inside the exterior shell) | no load, you see in through the door | the town (≈205k tris + townsfolk 132k) keeps drawing while you are inside; the Compatibility renderer allows only 8 omni + 8 spot lights per mesh and has no SDFGI/occlusion culling worth relying on; the orbit camera (zoom 2–8 m) clips through walls in a 8–10 m room; the exterior fronts are 0.4 m skins on convex box shells, so every shell would need rebuilding hollow; the Arcade has no shell yet |
| **B. Separate interior scene + short fade (recommended)** | the town is switched off while you are inside, so each room gets the whole mobile budget; own lighting / environment / fog per room; works the same on Steam, iOS and Android | a 0.3–0.5 s fade each way |

**Recommended (B), done like this:**
1. Each interior is its own scene `res://scenes/interiors/INT_<PLACE>.tscn`, built from Ops' GLB (`glb/INT_<PLACE>.glb`) plus a small script.
2. An `InteriorManager` (autoload, or a node in `main.tscn`) starts `ResourceLoader.load_threaded_request()` when the player comes within ~8 m
   of an `INT_<PLACE>_DoorIn` trigger, so the scene is already loaded when you press the door (no hitch on phones).
3. Enter: fade to black (0.35 s, a CanvasLayer ColorRect), instance the interior into `main` at a **pocket offset** far from the town
   (suggest `POCKET = Vector3(1000, 0, 0)`; Ops authors the room world-aligned, the game adds the offset), set the town, pier, sea, gulls,
   townsfolk and Watcher roots to `visible = false` + `process_mode = PROCESS_MODE_DISABLED` (they stay in memory, so going back out is instant),
   swap the WorldEnvironment to the interior's, teleport the player to `INT_<PLACE>_SpawnIn`, fade in. Exit is the reverse, spawning at `INT_<PLACE>_SpawnOut`.
   On a low-memory device the town can be freed instead and reloaded on exit (one setting).
4. The day/night clock keeps running inside; the interior script only reads it (window colour, lamp state, which NPCs are present).
5. Camera inside: clamp `view.gd` zoom to 1.6–2.6 m and add a SpringArm3D (or ray) collision so the camera never sits in a wall; ceiling heights below assume this.
6. Doors: the exterior door mesh stays shut; a "press to enter" prompt (tap on mobile) appears in the `DoorIn` trigger. Nice-to-have: a door-swing
   + warm light card in the doorway during the fade (the Ep82 "seen through the arcade door" shot, `refs/salvoltar/ep082_seen-through-arcade-door_*.jpg`).

**How the music zones see the player inside:** each interior scene contains its own `MusicZone` Area3D (`res://audio/music_zone.gd`)
covering the whole room, `music_priority = 3`, `zone_name` = `int_times` / `int_arcade` / `int_tavern`. Because the room sits at the pocket
offset, the teleport makes the player leave every town zone (body_exited) and enter the room zone (body_entered) on the next physics frame, so
HarbourAudio (an autoload, it survives the swap) crossfades with no new code. Cornelius adds playlists under `[music_zones]` (and
`.morning/.noon/.twilight/.dark` variants if wanted). Suggested small addition for Cornelius: an `interior` flag on the zone (or
`HarbourAudio.set_interior(true)`) to duck the sea/gull ambience bed by ~12 dB and add a room tone. Zone boxes are listed per room below,
in **room (world-aligned) coordinates**; the game adds `POCKET`. If option A is ever chosen instead, the same boxes work at the world
position as-is (priority 3 beats the frontage boxes, which are 1–2).

### 0.2 Naming conventions for Ops
| Thing | Name | Notes |
|---|---|---|
| Interior root | `INT_<PLACE>` | `<PLACE>` = `TIMES`, `ARCADE`, `TAVERN`. One GLB per interior: `glb/INT_<PLACE>.glb`, world-aligned (identity transform = the room sits inside its exterior shell) |
| Meshes | `INT_<PLACE>_<Part>` | e.g. `INT_TAVERN_Bar`, `INT_ARCADE_SkeeBall_A`. Repeated props: one mesh + linked duplicates (`INT_ARCADE_Mutoscope.001`…) so Godot can share the mesh |
| Emissive parts | `INT_<PLACE>_<Part>_Glow` | lamps, bulbs, orb, signs: material name ends `_Glow` so the game can drive them with the day/night clock |
| Swappable / animated | own node, own origin at its pivot | doors, press lever, claw, carousel, skee-ball targets, Salvoltar figure |
| Colliders | `COL_INT_<PLACE>_<what>-convcolonly` (boxes/convex) and `-colonly` (trimesh, floor only if needed) | same convention as v4/v5 (exporter adds `GH_`). Walls, counters, big props. No colliders on small props |
| Door (outside, enter trigger) | `INT_<PLACE>_DoorIn` | empty on the exterior door's outer face, at the threshold, sill height. Lives in the **exterior** world file (v6/v7), or in the interior GLB if simpler: give its world position either way |
| Door (inside, exit trigger) | `INT_<PLACE>_DoorOut` | empty on the inside face of the same door |
| Spawns | `INT_<PLACE>_SpawnIn` (inside, ~1.2 m in from `DoorOut`, facing into the room), `INT_<PLACE>_SpawnOut` (outside, ~1.2 m in front of the door, facing away from it) | facing = the empty's Blender +Y (= Godot −Z, Godot forward) |
| Music / room bounds | `INT_<PLACE>_Bounds` | cube empty, scale = half-extents, at the room centre |
| NPC spots | `INT_<PLACE>_NPC_<Role>` | facing as spawns |
| Interaction points | `INT_<PLACE>_IA_<Thing>` | where the player stands to use it, facing the object |
| Camera hints (optional) | `INT_<PLACE>_Cam_<Name>` | for the autopilot / screenshot tour |

### 0.3 Look, light and budgets
- Same look rules as the town: flat materials + vertex colour (surface kind in vertex alpha as `build_town.py` does), ink pass, grey-blue palette
  outside the windows, warm 2200–2700 K lamp light inside. Lighting is **baked into vertex colour/AO in Blender** (cheap on mobile) plus at most
  **4 real-time OmniLights per room** (no shadows, or 1 shadowed max on desktop) and emissive `_Glow` materials. No LightmapGI dependency.
- Windows: an unlit card behind each window with the outside colour (driven by the day/night clock) and the ink fog; no real view of the town.
- Budgets (visual tris, colliders not counted): **Times ≤ 40k, Tavern ≤ 50k, Arcade ≤ 60k (Salvoltar cabinet ≤ 4k + figure ≤ 6k included)**.
  Draw calls ≤ 60 per room (merge static props by material; one 1024² or 2048² atlas per room for signs/labels; repeated machines share a mesh).
  NPCs are extra: up to 4 full townsfolk-style NPCs (≈16.5k each today, ask Ops for ≤ 8k interior LOD), crowds as 2D ink cut-out cards or ≤ 2k-tri figures.
- Signs and lettering: Crimson Text (OFL, already in `assets/fonts/`) or Blender Bfont, baked to the atlas. Canon spellings only (see each room).

---

## (a) THE GREY HARBOUR TIMES office

**Exterior (v5):** the quay-front building `GH_PF_GreyHarbourTimes_Body`, shell x 8.22..17.54, z 26.31..34.69, eaves y 6.67, front to the sea (−Z),
sign board GREY HARBOUR TIMES at x 10.2..15.8, y 3.24..3.86. Its music frontage box is `grey_harbour_times=[12.9, 2, 23.75, 9.4, 8, 5.5]` (z 21..26.5).
Ground floor fronts (v4 `V4F_GreyHarbourTimes_Front`, face at z ≈ 26.5): **plank door with top light at x 15.4 (14.85..15.95), 1.1 × 2.15 m**, the 5×2-pane
press-office window at x 12.0 (2.2 × 1.5 m, sill 0.85), a small boarded window at x 9.45, a boarded side window on the west wall at z 30.4..31.5.

**No episode shows the Times interior** (Ep135 shows only the masthead, a hawker and readers on the quay). The room is invented, period-true, and
dressed with canon headlines.

**Room:** inner x 8.95..17.35 (8.4 m) × z 26.85..34.45 (7.6 m), floor y 0.
- Front office z 26.85..30.2, ceiling **3.0 m** (beams at 2.8).
- Press hall z 30.2..34.45, open to the roof trusses, ceiling **5.6 m** (the press is the drama of the room).
- Partition at z 30.2: timber + half-glazed screen, a 1.4 m opening at x 12.0..13.4, a counter flap at x 15.0..16.4.
- `INT_TIMES_DoorOut` (15.4, 0, 26.85), `INT_TIMES_SpawnIn` (15.4, 0, 28.05) facing +Z. `INT_TIMES_DoorIn` (15.4, 0, 26.4), `INT_TIMES_SpawnOut` (15.4, 0, 25.2) facing −Z.

```
 +Z (inland)                                                        x →
 z 34.45 +----------------------------------------------------------+
         | [TYPE CASES 2.0x0.6]  [   FLATBED PRESS 3.2 x 1.6   ]  [PAPER |
         | [LINOTYPE 1.6x1.2  ]  [   (lever, drum, fly-sheets) ]  [STOCK]|
         |                                                         [rolls]|
         | [MORGUE / back-issue                 press hall  5.6 m    [DRYING|
         |  cabinets 2.4x0.5]                                        RACK ] |
         |              [EDITOR'S ROLL-TOP DESK]  [stairs to loft, decor] |
 z 30.2  +=======[opening x12.0-13.4]=====[COUNTER FLAP x15-16.4]=======+
         | [NEWS STAND / reading desk]     front office  3.0 m   [phone]|
         | [ticker on pedestal] [bench]   [TYPEWRITER DESK]   [bundles] |
 z 26.85 +--[boarded x9.45]----[PRESS WINDOW x12.0, 2.2 m]----[DOOR x15.4]--+
        x 8.95                                                    x 17.35
 −Z (quay / sea)
```

**Props**
| Prop | Size (m) | Priority |
|---|---|---|
| Flatbed / Wharfedale-type cylinder press with a pull lever, fly-sheet board, ink drum (animated attract loop) | 3.2 × 1.6 × 1.8 | must |
| Front counter + flap, half-glazed partition | 8.4 × 0.15 × 2.4 | must |
| Typewriter desk (1900s upright typewriter, swivel chair, spike of copy) | 1.2 × 0.7 × 0.75 | must |
| Newspaper reading stand / slope desk with today's issue + rack of back issues | 1.6 × 0.6 × 1.2 | must |
| Editor's roll-top desk, green-shade lamp, candlestick telephone | 1.5 × 0.8 × 1.2 | must |
| Type cases (compositor's frame) with composing stick | 2.0 × 0.6 × 1.4 | must |
| Bundles of tied newspapers by the door (hawker pick-up) | 0.5 × 0.4 × 0.3, ×6 | must |
| Morgue / back-issue cabinets (lore collectibles) | 2.4 × 0.5 × 2.0 | nice |
| Linotype (1890s+) | 1.6 × 1.2 × 2.1 | nice |
| Stock-ticker on a glass dome pedestal with tape | 0.4 × 0.4 × 1.2 | nice |
| Drying rack of printed sheets, paper rolls, ink cans, galley trays | various | nice |
| Pinned front pages wall (5–8 framed headlines) | 0.6 × 0.8 each | must (they are the lore) |
| Pigeon on the press-window sill, pigeon-post cubby | small | nice |
| Stair to the loft (decor, blocked by a chain "STAFF") | 1.0 × 3.0 | nice |

**Lighting:** daytime cold grey light through the press window (window card follows the clock), two green-shade desk lamps (warm), one hanging
pendant over the press, a hard rim from the high side window in the press hall. Mood: busy, papery, ink-smelling, slightly paranoid. At dark
only the editor's lamp and the press pendant are lit.

**Lore tie-in (canon):** the Times is the town's paper (Ep135: hawker shouting the GREY HARBOUR TIMES, the Watcher with his Watcher lapel patch:
"I am the news."). Front pages on the wall and in the back-issue cabinets are written from the episodes, e.g.: SALVOLTAR FAN CLUB QUEUE REACHES THE
PIER (Ep94), "IT IS ALL GONNA CHANGE" SAYS SALVOLTAR (Ep18), PSY-CORP SPONSORS FROG RAIN FORECAST (Ep115), JELLY JOY BLIMP DROPS CANDY ON THE
HARBOUR (Ep121), PSY-CORP SCIENTISTS THROWN FROM TAVERN (Ep154), MEAT Clown Convention Comes to Town (Ep64), ATLANTEANS SEARCH MARKET FOR SELKIE (Ep137),
SIRENA HEARD SINGING OFF THE BUOY (Ep116/219), BUREAU OF SAND RAISES FEES, prices in **Groten** (the paper costs 1 Groten). PSY-CORP
adverts in the classifieds.

**NPCs**
| NPC | Where | Does |
|---|---|---|
| The Editor (green eyeshade, sleeve garters, waistcoat) | roll-top desk `INT_TIMES_NPC_Editor` | reads proofs, answers the phone, gives "assignments" (go and look at X: soft quest hooks to town places) |
| The Hawker (Ep135 look: flat cap, moustache, scarf, black coat) | by the bundles / the door | collects a bundle, goes out, comes back (enters/leaves through the door on a timer); outside he is the quay hawker |
| Printer's devil (boy, apron, inky) | press | works the press lever on its attract loop, sweeps |
| A Bureau of Sand crab clerk (reuse `BureauCrab_*.glb`) | counter | nice: delivers forms once per in-game day |

**Interactive objects:** read today's issue (a lore page UI, swipe on mobile); back issues = collectible lore pages, one per episode headline;
the press (pull lever: prints the issue, 3 s loop); the typewriter (the Watcher types his one line, pre-written); the candlestick telephone rings
now and then (the phone-booth network, "1912 calling", Ep93); the ticker spits a one-line rumour.

**Triangle budget:** ≤ 40k (press 6k, Linotype 3k, desks/cases 8k, shell 6k, props 12k, signs 2k).

**Music zone:** `int_times = [13.15, 2.8, 30.65, 8.4, 5.6, 7.6, 3]` (room coordinates). Mood: busy clatter, ticking typewriter and press rhythm,
dry humour, ink and paranoia; "paperwork" cousin of `paperwork-in-the-sand.ogg` but drier and more urgent; quieter at dark (one lamp, the editor alone).

---

## (b) THE GREY HARBOUR ARCADE (Salvoltar centrepiece)

### Where it stands: proposal (no building exists yet)
Nothing in town.glb, v4, v5 or v6 is an arcade (the Market pier has a small SALVOLTAR'S FORTUNES booth, not the Arcade). The episodes always put the
Arcade **on the waterfront, on a pier or boardwalk, with a queue along the planks and ships behind**: Ep18 (brick, green arched canopy, on a pier),
Ep94 (stone pavilion on piles seen *across the water* from the main pier: "Salvoltar has a fan club"), Ep97/103 (teal-green timber, gabled, on a dock),
Ep107 (dark timber, neon sign, SALVOLTAR FORTUNES board), CEC's Drive `Arcade_front.jpeg` (timber boardwalk front, porch roof on posts, double
glazed doors, outlined sign THE GREY HARBOUR ARCADE, bollards and rope).

**Proposal: an arcade pier + pavilion on Ops' reserved `PIER_SLOT_W1`** (root (−18, 0, 15.97) on the sea wall, slot end (−18, 0, −8.03)):
- Pier walkway (KIT_DeckSection_3m, 2.78 m wide) from the quay z 16.0 out to z 6.0: the queue stands here, as in Ep18/Ep94. Needs the sea-wall opening x −20.15..−15.85 (in `piers_berths.json`).
- Pavilion shell x −23.2..−12.8 (10.4 m) × z −8.0..6.0 (14 m), deck y 0, eaves ~5.0 m, gable to the town. Front (landward, +Z) face at z 6.0 in the
  `Arcade_front.jpeg` style: porch roof on posts, double doors with glazing, outlined sign THE GREY HARBOUR ARCADE (+ a smaller bulb marquee with the
  lighthouse emblem, Ep82), SALVOLTAR FORTUNES hanging board (Ep107). The east face (toward the main pier) carries a second lit sign so the Ep94
  across-the-water view works from the main pier.
- It sits right in front of the quay Tavern building (x −18.5..−9.3) and is seen from the plaza and the whole main pier.
- Costs: it takes the two future berths `BERTH_SlotW1_E/W` (z −6..8) alongside the pavilion; boats can still lie along the walkway part. Its SE corner (−12.8, −8)
  is ~0.2 m from the edge of `LANE_West_Inner` (centre (−10, −8), 6 m wide): Ops please re-run the lane/berth clearance check and nudge the lane point
  (−10, −8) → (−9.5, −8) if needed.
- **This exterior is extra Blender work** (pier + pavilion shell + front + colliders), best folded into the next world version after v6.
- **Fallback if CEC wants no new exterior:** turn the quay "TAVERN" building (x −18.5..−9.3, z 26.4..34.7, door at x −15.5, z ≈ 26.5, facing −Z) into the
  Arcade, since the Tavern now lives in the plaza building. The room would be 8.9 × 7.9 m, so drop one skee-ball lane and the carousel.

**Room (pier pavilion):** inner x −23.0..−13.0 (10.0 m) × z −7.8..5.8 (13.6 m), floor y 0 (deck), ceiling **4.5 m** to the tie-beams, open trusses and
a clerestory band of small windows above 3.2 m (Ep61). Door: double doors 1.6 × 2.3 m centred at x −18.0 on the landward wall.
`INT_ARCADE_DoorOut` (−18.0, 0, 5.8), `INT_ARCADE_SpawnIn` (−18.0, 0, 4.6) facing −Z (toward Salvoltar). `INT_ARCADE_DoorIn` (−18.0, 0, 6.2),
`INT_ARCADE_SpawnOut` (−18.0, 0, 7.4) facing +Z (toward the quay).

```
 −Z (sea)                                                          x →
 z −7.8 +------------------------------------------------------------+
        |              (  arched alcove, gilt "Salvoltar" plaque  )      |
        | [SALVOLTAR]        [  S A L V O L T A R  ]        [PRIZE      |
        |  1 GROTEN           cabinet 1.1x0.9x2.4           COUNTER   ] |
        |                    rope o----o  o----o             ships in   |
        | [SKEE-BALL A]      rope |    |  |    |             bottles    |
        | [SKEE-BALL B]  queue    | CHECKER AISLE |  [MUTOSCOPE x3      ]|
        | [SKEE-BALL C]   ~~~>    |  2.2 m wide   |  [MAGIC-LANTERN     ]|
        |  lanes 0.8x3.4          |               |  [ CABINETS  x3     ]|
        |                         |               |  [BAGATELLE][PINBALL]|
        | [CLAWS R US crane]      |               |  [GRIP / LOVE TESTER]|
        | [SHELL SLOT "gold rain"]|               |  [SEAGULL CAROUSEL ] |
        | [GHOST ORCHESTRION]     |               |   (kiddie ride)      |
        | [FARMER CORN popcorn]   [GROTEN EXCHANGE booth]                |
 z 5.8  +--------------------[ DOUBLE DOOR x −18.0 ]--------------------+
       x −23.0                                                    x −13.0
 +Z (pier walkway → quay)          overhead: hanging blue whale (Ep52), string bulbs (Ep61/85/90)
```
The checker aisle (Ep90: black/cream checker running from the door to Salvoltar's alcove; Ep52: teal/cream checker) splits a plank floor (Ep61/Ep85).
The velvet-rope queue runs down the aisle to Salvoltar; queue NPCs fill it.

**Props**
| Prop | Size (m) | Priority | Episode / period |
|---|---|---|---|
| **Salvoltar** fortune machine (cabinet + swappable figure, spec below) | 1.1 × 0.9 × 2.4 | must | Ep61/82/85/90 |
| Arched alcove frame + gilt "Salvoltar" plaque + purple back-glow | 2.4 × 0.4 × 3.2 | must | Ep90 |
| Velvet rope queue posts (brass, 8) + ropes | 0.3 × 0.3 × 0.95 each | must | Ep61 |
| Skee-ball alleys ×3 (wood, ring targets 10/20/30/40/50, 5-digit nixie-style score box, two lamps per lane) | 0.8 × 3.4 × 1.1 each | must | Ep61/52 |
| CLAWS R US crane / digger (glass case, brass claw, ships-in-bottles, coin box, bulb or neon border) | 1.0 × 0.9 × 2.0 | must | Ep5/87 (Erie Digger 1920s) |
| Groten exchange / change booth (cashier window, coin trays, "1 GROTEN" plate) | 1.6 × 1.0 × 2.3 | must | Ep52/82/107 |
| Mutoscopes ×3 (cast-iron, hand crank, hooded viewer: "THE SELKIE'S FAREWELL", "SIRENA SINGS", "THE GALLEON RETURNS") | 0.6 × 0.6 × 1.7 each | must | 1895–1920s |
| Magic-lantern cabinets ×3 (wood uprights with a glowing glass "screen" playing a looping flip-book) | 0.7 × 0.7 × 1.8 each | must | the glowing cabinets in Ep61/90, made period |
| Bagatelle table (pins, cups, spring plunger) | 1.4 × 0.6 × 0.9 | must | 1870s+ |
| Early pinball (glass top, backglass "PSY-CORP JELLY JOY", bells) | 1.3 × 0.6 × 1.6 | must | late 1920s–1931 (period stretch, CEC asked) |
| Salvoltar, the 1 Groten fortune machine (purple suit + top hat, crest "Salvoltar", "1 GROTEN" plate) | 0.9 × 0.9 × 2.3 | nice (same cabinet kit, own GLB) | Ep52 |
| Red shell-slot "gold rain" (lever, 3 reels of golden shells, payout tray) | 0.5 × 0.5 × 1.4 | nice | Ep148 |
| Ghost orchestrion / phonograph "jukebox" (green glow, plays sea shanties) | 1.2 × 0.7 × 2.0 | nice | Ep97 |
| Seagull carousel kiddie ride (striped canopy, 5 gulls in shell-boats) | Ø 1.6 × 2.0 | nice | Ep107 |
| Grip / love tester ("TEST YOUR NERVE") | 0.5 × 0.5 × 1.8 | nice | 1900s |
| FARMER CORN popcorn cart ("WE PROMISE", dripping caramel) | 1.0 × 0.6 × 1.8 | nice | Ep85/90 |
| Prize counter: ships-in-bottles, tickets, Hidden Cove tickets | 2.0 × 0.6 × 1.0 | nice | Ep5/85 |
| Hanging blue whale (ceiling, cut-out/low-poly; v6 has a whale folder) | 6 × 2 × 1.5 | nice | Ep52 |
| String bulbs, 4 runs; bulb marquee "GREY HARBOUR ARCADE" inside over the door | — | must | Ep61/85/90 |

**Salvoltar (PLACEHOLDER look, to be replaced with CEC's reference).** Sheet: `refs/salvoltar/SALVOLTAR_PLACEHOLDER_CONCEPT_SHEET.jpg`.
- *What the episodes show:* a waist-up gentleman automaton, **no turban**: black **bowler/derby** (Ep82/85; Ep61 draws it as a taller purple-black top hat),
  slicked dark hair, pale grey-white face with heavy dark brows, narrow eyes, a **waxed, curled handlebar moustache** and a thin chin strip; **teal-blue suit**
  (purple-tinted in Ep61's light), white shirt, **gold/orange tie**, pin-striped waistcoat glimpsed; long pale hands with spread fingers hovering over or
  cupping the orb. A **dark crystal ball with a swirling black vortex inside and a magenta-purple glow** around it, on a low brass/wood stand.
- *Cabinet, two variants seen:* (1) Ep61/Ep82: a **glass bell jar** with a copper/brass cap and finial on a carved dark-wood + brass pedestal; a cream
  plaque lettered "Salvoltar" (serif) on the dome top; a round brass speaker grille on the front of the base; **"INSERT GROTEN"** coin slot (brass bezel,
  serif caps); a ticket slot with a "FORTUNE" boss below; printed cream tickets. (2) Ep85/Ep90: a **tall wooden booth** with a glass front, carved crest on
  top, gilt plaque "SALVOLTAR", a small second plaque, a brass ticket printer on the ledge with a paper roll, a lower ticket slot; Ep90 puts it at the end of
  the hall in an arched alcove under its own "Salvoltar" sign. Lights: only the orb's purple glow + the arcade's warm bulbs.
- *Placeholder build (mix of both):* a tall carved wood booth (variant 2) whose upper half is a glazed case **containing a bell jar** (variant 1) over the
  figure; plaque "Salvoltar" on the crest; INSERT GROTEN slot, speaker grille, FORTUNE ticket slot and printer on the front ledge.
- *Swappable figure:* the cabinet and figure are **separate files**: `glb/INT_ARCADE_Salvoltar_Cabinet.glb` (cabinet, glass, bell jar, plaque, slots, orb
  stand, empty `INT_ARCADE_Salvoltar_FigureMount` at the figure's waist pivot) and `glb/Salvoltar_Figure_PLACEHOLDER.glb` (figure only, root at the mount,
  ≤ 6k tris, its own small rig: root, spine, chest, neck, head, jaw, brow, eyelids, upperarm/forearm/hand L/R, 2-bone finger groups; clips `Salvoltar_Sleep`,
  `Salvoltar_Wake`, `Salvoltar_Gaze` (hands circle the orb), `Salvoltar_Speak` (jaw + head nods), `Salvoltar_Dispense` (one hand gestures to the slot),
  `Salvoltar_Idle`). The **orb is a separate mesh** (`INT_ARCADE_Salvoltar_Orb_Glow`) on the cabinet, not on the figure, so a new figure never touches it.
  When CEC's reference arrives, only the figure GLB is replaced; mount, clips and names stay. The Ep52 cabinet is the same fortune-teller, Salvoltar, with its own figure and a 1 GROTEN plate (`INT_ARCADE_Salvoltar_1Groten_Cabinet.glb`).

**Lighting:** warm string bulbs overhead (2400 K) as emissive + 2 omni lights; each machine's own glow (marquees, lantern screens, crane border) as emissive;
Salvoltar's alcove is the hottest spot: one purple OmniLight (no shadow) pulsing with the orb, and the floor near it tinted purple (Ep61/Ep85). Clerestory
windows read grey by day, black by night. Mood: bright, noisy and kind of haunted, getting stranger at dark (more odd patrons, the orchestrion glows green).

**Lore tie-in (canon):** the **Grey Harbour Arcade** draws the town "like lantern fish to a haul" (Ep18); **Salvoltar** is the town's fortune authority:
"It is all gonna change! Salvoltar says so!" (Ep18), "Salvoltar... always hits the target" (Ep61), "Salvoltar's prophecy was right... after all" (Ep39),
fortunes for **two Groten** (Ep107), a fan club and long queues (Ep85, Ep90, Ep94), the cryptic tickets ("THE HIDDEN COVE", Ep85). Coin plates read
**1 GROTEN** (Ep52); that machine is also Salvoltar ("heavy with silver", Ep52); ghost shanties from the machine (Ep97); CLAWS R US ships-in-bottles (Ep5/87).
Mutoscope reels show **Selkie** and **Sirena**; the pinball backglass is a **PSY-CORP** Jelly Joy advert (Ep121), which the Watcher can be wry about.
Spelling on all machine plates: "Salvoltar" (the canon form, `CANON.md`).

**NPCs**
| NPC | Where | Does |
|---|---|---|
| Change-booth cashier | Groten exchange | sells Groten tokens / gives change, one line per visit |
| The Captain (pink-skinned, black beard, blue uniform, white gloves; Ep5/87) | CLAWS R US | plays the crane on a loop, wins a ship-in-a-bottle now and then: "Watch and learn, old lighthouse." |
| Kids at skee-ball (boy in blue jacket, girl in yellow raincoat; Ep61/85) | lanes A/B | throw on a loop, cheer "Bullseye! No way!" |
| The queue (sailor, elderly woman, bearded man in yellow, pale vampire-like figure, purple alien; Ep61/85/90) | rope line | 6–8 figures, shuffle forward every 20–30 s; ink cut-out cards or ≤ 2k-tri figures |
| Yellow-jacket man (Ep97) | by the orchestrion | at dark: panics about the ghost singing shanties |

**Interactive objects**
- **Salvoltar gives fortunes:** pay 2 Groten (Ep107) at the slot → Wake → Gaze (orb brightens, Ep85 "It's glowing even brighter") → Speak (a pre-written line,
  voiced by a commercial-safe TTS or actor) → Dispense (a ticket card UI; tickets are collectible). Lines can draw on the EYE SEE THEM "SALVOLTAR SAYS"
  set (lore-pdfs) and on episode lines ("Your path is fraught with perils untold... Laughter is the compass", Ep61). The queue lets the player cut in (comic beat) or wait.
- Skee-ball, crane, bagatelle and pinball are **playable** as short one-touch mini-games (mobile-friendly: swipe to roll, tap to drop) or at least run
  attract loops (lights, sounds, idle animation) when no one plays. Mutoscopes and magic-lantern cabinets play short flip-book loops (texture atlas, 8–12 frames).
- Prize counter: swap tickets for ships-in-bottles (collectibles). Salvoltar's 1 Groten cabinet gives the "heavy with silver" fortune (Ep52). Shell slot: rare gold-rain jackpot (Ep148).

**Triangle budget:** ≤ 60k (shell + trusses 8k, Salvoltar cabinet 4k + figure 6k, Salvoltar 1 Groten figure 4k, skee-ball 3 × 2k, crane 3k, mutoscopes 3 × 1.2k shared,
lantern cabinets 3 × 1.5k shared, bagatelle 1.5k, pinball 2.5k, booth 2.5k, carousel 4k, whale 2k, props/rope/bulbs 8k).

**Music zone:** `int_arcade = [-18.0, 2.25, -1.0, 10.0, 4.5, 13.6, 3]` (room coordinates). Mood: whimsical nocturnal carnival, mechanical nostalgia, a bit
haunted (the EYE SEE THEM arcade notes: barrel organ, hurdy-gurdy, glass harmonica, skee-ball and pinball-bell textures). `the-grey-harbour-arcade.ogg` already
exists. Optional inner zone `int_arcade_salvoltar = [-18.0, 2.0, -6.0, 4.0, 4.0, 3.6, 4]` around the alcove for a Salvoltar sting (mechanical organ /
theremin, the unresolved four-note motif), ducked while he speaks.

---

## (c) THE GREY HARBOUR TAVERN (plaza building)

**Exterior (v5):** the plaza building that was the Ship Chandler (`GH_PF_Chandlery_Body`, shell **x −5.17..5.10, z 33.99..42.24**, eaves y 6.98), fascia now
**GREY HARBOUR TAVERN** (godot-pier round 3), bracket sign ALES · SUPPER. Front to the plaza (−Z) at z ≈ 34.1 (`V4F_Chandlery_Front`): Georgian timber
shopfront, **door with top light at x 0.0 (−0.58..0.58), 1.15 × 2.35 m**, two 5×2-pane shop windows at x ±2.9 (2.3 × 1.85 m, sill 0.95) on stone plinths,
pilasters at x ±1.55 and ±4.85, ground storey 3.4 m.
Note on the bounds in the brief: **x −5.5..5.5, z 29.5..34.3 is the frontage strip in front of the shopfront** (the `town_1840s_fronts_2` music box and
the plaza setts with the ChandStock props), not the building. The room goes **behind** the front, inside the shell, z 34.5..41.9.

**Room:** inner x −4.9..4.9 (9.8 m) × z 34.5..41.9 (7.4 m), floor y 0, ceiling **3.3 m** with exposed beams at 3.0 m (Ep64/Ep201).
`INT_TAVERN_DoorOut` (0, 0, 34.5), `INT_TAVERN_SpawnIn` (0, 0, 35.7) facing +Z. `INT_TAVERN_DoorIn` (0, 0, 33.9), `INT_TAVERN_SpawnOut` (0, 0, 32.7) facing −Z
(check: the ChandStock/buoy props stand at x ±2..4.7, z 32.6..33.8, the door path x ±0.6 is clear).

```
 +Z (back)                                                          x →
 z 41.9 +-----------------------------------------------------------+
        |[KITCHEN DOOR]  [ BACK BAR: bottles, casks, MEAT Clown       |
        | (closed, the   [ CONVENTION banner above (Ep64)    ]        |
        |  ejection door)[============ BAR 5.6 x 0.6 =========]  [STAIRS|
        |                  o  o  o  o  o  o   stools               up  ]|
        |[UPRIGHT PIANO]                                       (decor) |
        |[musician spot]  (o)barrel  ( O )round   ( O )round  [HEARTH +|
        |                  table      table        table      settle  ]|
        |  ( O )round    (o)barrel   SHIP'S WHEEL + framed ship on wall |
        |[SHOVE-HA'PENNY]          [NOTICE BOARD]       [DARTBOARD]    |
        |[harpoon rack: "NO HARPOONS ALLOWED INSIDE"]                  |
 z 34.5 +---[SHOP WINDOW x −2.9]--------[DOOR x 0]------[SHOP WINDOW x +2.9]---+
       x −4.9                                                      x 4.9
 −Z (plaza)
```

**Props**
| Prop | Size (m) | Priority | Episode |
|---|---|---|---|
| Bar counter (panelled, brass foot rail) + 6 stools | 5.6 × 0.6 × 1.1 | must | Ep201/64 |
| Back bar: shelves, bottles, 3 casks on a stillage, mirror | 5.6 × 0.5 × 2.4 | must | — |
| Round tables ×3 + chairs (12) | Ø 0.9 × 0.75 | must | Ep201 |
| Barrel tables ×2 + stools | Ø 0.6 × 1.0 | must | Ep201 |
| Ship's wheel on the wall, framed ship painting, nets, glass floats | wheel Ø 1.2 | must | Ep201 |
| Hanging oil lanterns ×5 (emissive) | 0.3 × 0.5 | must | Ep201/64 |
| "NO HARPOONS ALLOWED INSIDE" sign + harpoon rack just inside the door | 0.8 × 0.6 | must | Ep201 |
| MEAT Clown Convention banner (cloth) over the bar | 3.0 × 0.7 | must | Ep64 |
| MEAT Clown sandwich board ("Angel Wings – 10 Groten", Ep71) and menu chalkboard ("Ocean-Sourced fish-like meat food cutlets – 2 Groten", Ep2; "MEAT-like PRODUCTS 20% OFF", Ep136) | 0.6 × 0.5 × 1.1 / 1.2 × 0.8 | must | Ep2/71/136 |
| Hearth (cast-iron stove or brick fireplace) + high-backed settle | 1.6 × 0.6 × 1.4 | must | — |
| Upright piano (or a stool + fiddle case for a musician) | 1.5 × 0.6 × 1.3 | nice | music tie-in |
| Shove-ha'penny board, dartboard (period pub games) | small | nice | — |
| Notice board (MEAT Clown flyers, "rooms to let", Times front page) | 1.0 × 0.8 | nice | — |
| Stairs to the rooms (decor, rope across) | 1.0 × 3.4 | nice | — |
| Kitchen door (closed; the bouncer's ejection door) | 0.9 × 2.1 | must | Ep154 |
| Shop-window interior: half-curtains on brass rails, window seats | 2.3 wide ×2 | must (matches the exterior) | — |

**Lighting:** the warmest room in the game: hearth glow (one flickering OmniLight), lanterns (emissive + one omni over the bar), the shop windows showing the
plaza's colour (cold by day, near-black blue at dark with the plaza lamps). Ep154's door glow (deep amber) is the target colour. Smoky haze as a cheap fog in
the room's WorldEnvironment. Mood: warm, smoky, funny and melancholy; fullest at twilight and dark, half-empty in the morning.

**Lore tie-in (canon):** the **Grey Harbour Tavern** (on-screen variants GREY HARBOR / GREY HABOUR / GREY HARBOUR TAVERNA, Ep64/201) is where MEAT Clown
sells his "Ocean-Sourced fish-like meat food cutlets" (2 **Groten**, Ep2), Angel Wings (10 Groten, Ep71) and MEAT Clown Industries' 20 % off (Ep136); the
MEAT Clown Convention (Ep64); "the tavern wears a lighthouse of brass and bulbs, guiding the thirsty home" and NO HARPOONS ALLOWED INSIDE (Ep201); the
bouncer throwing out **PSY-CORP** scientists: "All you PSY-CORP scientists are causing a skirmish!" (Ep154). Menu jokes from the EYE SEE THEM pack: Special
Meat Pie (7 Groten), Bottomless Stew, the drink "The Watcher" (it watches you drink it). Overheard talk mentions **Selkie** (the swim-away bride, Ep157) and
**Sirena**'s song. Canon spelling on the inside signage: "Grey Harbour Tavern".

**NPCs**
| NPC | Where | Does |
|---|---|---|
| Barkeep | behind the bar `INT_TAVERN_NPC_Barkeep` | polishes glasses, serves (menu UI in Groten) |
| Long-haired sailor storyteller (Ep201) | round table 1 | raises a toast, tells a tall tale (pre-written) |
| Woman with the camera (Ep201) | round table 2 | photographs the Watcher when he enters (Ep201's Polaroid; suggest a period box camera, see questions) and hands him the photo |
| Bearded fisherman with steaming mug + yellow-raincoat man (Ep64) | barrel table | chat pair, "Masters of mesmerization" |
| The bouncer (red beanie, big beard, navy pea coat; Ep154) | by the kitchen door | twice a day throws a PSY-CORP scientist (white coat, glasses) out of the kitchen door (an animated beat, off-screen thud) |
| MEAT Clown (Ep2/Ep136 look: clown face, bell, MEAT apron or striped shirt + green hat) | by the sandwich board | pitches his products in the evenings |
| Musician (fiddle or piano) | piano spot | plays when Cornelius' tavern track plays; the "D–F–E" Grey Harbour motif as a drunken fiddle line (EYE SEE THEM notes) |

**Interactive objects:** order at the bar (food/drink menu, Groten; a drink can trigger a short wry Watcher line); sit by the hearth to pass time to the next
day/night period (calls the day/night clock); the notice board (lore pages); spin the ship's wheel (a creak, the lanterns sway); shove-ha'penny (tiny
mini-game, optional); the musician (tap to request a tune).

**Triangle budget:** ≤ 50k (shell + beams 6k, bar + back bar 8k, tables/chairs 10k shared, hearth 3k, piano 2.5k, lanterns 1.5k, wheel 1k, signs 2k, props 10k).

**Music zone:** `int_tavern = [0.0, 1.65, 38.2, 9.8, 3.3, 7.4, 3]` (room coordinates). Mood: the warmest, most human place: Hardanger fiddle and accordion,
3/4 ↔ 6/8 sea-shanty pulse, laughter and melancholy, glasses and floorboards as texture; busier at twilight/dark, a lone fiddle in the morning.
Note: `npc_config.cfg` still names this building's outdoor box `ship_chandler`.

---

## Build order for Ops (one Blender job at a time, after v6)
1. **INT_TAVERN** (the exterior exists, no open questions).
2. **INT_TIMES** (exterior exists).
3. **Arcade exterior** (pier W1 + pavilion) once CEC confirms the site, then **INT_ARCADE** with the Salvoltar cabinet + PLACEHOLDER figure as separate GLBs.
Deliver to `interiors/glb/`: `INT_<PLACE>.glb`, a short `INT_<PLACE>.json` (empties in Godot coords, tri counts, collider list), one preview PNG per room.

## Open questions for CEC
1. Arcade site: the new arcade pier + pavilion on `PIER_SLOT_W1` (recommended, matches Ep18/94/97/107 and your Arcade_front image), or the quay "TAVERN" building as a cheaper fallback?
2. Salvoltar's real look: bowler (Ep82/85) or top hat (Ep61)? Bell jar or wooden booth? (The placeholder mixes both until your reference arrives.)
3. Two taverns: the quay building (x −13.9) still says TAVERN with an ALES · WINES · SPIRITS awning. Keep both, rename the quay one, or make it the Arcade (question 1)?
4. Ep201's woman uses an instant (Polaroid-style) camera, which is post-period. Keep it as a deliberate Grey Harbour oddity, or swap it for a period box camera?
5. Pinball proper dates from about 1931 (bagatelle is 1870s+). OK to include a late-1920s/1931 pinball as a period stretch?
6. Should mini-games (skee-ball, crane, pinball) be really playable for launch, or attract loops first and playable later?
7. Fortune lines and newspaper headlines: may I draft them from the episodes and the EYE SEE THEM pack for your approval, and will Salvoltar's voice be an actor or a commercial TTS?

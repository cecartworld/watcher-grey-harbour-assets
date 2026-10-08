# Grey Harbour v5/v6 world: zones (for music)

Godot coordinates in metres: x is east, y is up, and **−Z is out to sea** (Blender (x, y, z) → Godot (x, z, −y)).
Bounds are rough axis-aligned boxes, measured from the v6 blend (object bounding boxes, `work/zone_probe.json`), `piers_berths.json` and `whale_band.json`.
They overlap where areas meet (for example quay/tavern and beach/booth/Bureau). Give the smaller, more specific zone priority.
"y" is listed only where height matters (cliff, lookout).

| # | Zone | x min..max | z min..max | Mood (one line) |
|---|------|-----------|-----------|-----------------|
| 1 | **Open sea / whale band** | −150..150 (whale only in −150..−52, −8..11, 49..150) | −215..−170 | Vast, slow and lonely: grey swell, distant fog horns, something huge breathing out there |
| 2 | **Outer harbour / galleon water** (beyond the pier end) | −40..40 | −60..−25 | Eerie and suspended: the ghost galleon looming in the fog, creaking rigging |
| 3 | **Main pier** | −1.4..1.4 | −46..16 | Wistful solitary walk: creaking boards, lapping water, gulls overhead |
| 4 | **Inner harbour & moorings** (sloops, buoy, berths, lanes) | −30..10 | −20..16 | Gentle working calm: boats knocking at their moorings, ropes and bells |
| 5 | **Sea wall & quay edge** | −66..18.5 | 15.9..18.9 | Bracing and salty: spray on old stone, the town at your back |
| 6 | **Quay / street** (flagstone quay street) | −36..18.5 | 16..25.5 | Everyday harbour bustle: carts, chatter, a tune drifting from the tavern |
| 7 | **Grey Harbour Arcade** (quay building, ex-"TAVERN", its canopy, marquee and SALVOLTAR FORTUNES board; door (−15.5, 0, 26.4) faces −Z) | −18.6..−8.5 | 24.8..34.7 | Bright, mechanical and a little uncanny: penny-arcade clatter, a music-box orchestrion, Salvoltar's low voice behind the glass |
| 8 | **Plaza / Grey Harbour Tavern** (ex-Ship Chandler; the only Tavern, door x −0.065, z ≈ 34.1, faces −Z) | −6.7..6.5 | 25.5..42.2 | Civic and market-ish outside, warm and convivial at the door: fiddle, clinking mugs, laughter behind glass |
| 9 | **Grey Harbour Times** | 8.2..17.7 | 25.5..34.7 | Inquisitive and busy: clattering press, typewriter rhythm, rumours |
| 10 | **Warehouse No. 3** | −34.3..−19.5 | 24.7..44.4 | Heavy, dusty and industrial: crates, hoists, low drones |
| 11 | **Net Alley** | −21..−18.5 | 26.4..44 | Tight and shadowy: drying nets, dripping, a hint of mischief |
| 12 | **Stair Alley** | −9.5..−5 | 26.4..42.5 | Narrow and expectant: footsteps echo, the climb ahead |
| 13 | **Cliff stairs** (y 0..13.2) | −13.9..−6.1 | 42.5..52.8 | Climbing and effortful: wind rising with every flight |
| 14 | **Lookout** (cliff top, bench, shed, flagpole; y ≈ 13) | −8..4.4 | 50.9..56.3 | Expansive and contemplative: the Watcher's post, whole harbour below, open sky |
| 15 | **Cliff top / backland heath** (y ≈ 13) | −74..62 | 44..80 | Bleak and windswept: moorland hush, distant gulls |
| 16 | **Boathouse** (walls, piles, slipway, rowboat) | −46.1..−37.8 | 3..17.7 | Hollow and damp: drips, lapping under the boards, quiet craftsmanship |
| 17 | **Beach** (sand and shingle, net sheds, net racks, dead tree) | 19..47 | 18..40 | Melancholy shoreline: surf and foam lines, gull cries, beachcombing |
| 18 | **Beach booth** | 38..42 | 23.5..27.6 | Whimsical and slightly uncanny: a strange little stall on the sand |
| 19 | **Bureau of Sand** (crab office, ramp, lunch spot) | 44..49.5 | 30..35.5 | Comic bureaucracy in miniature: pizzicato, typewriter ticks, tiny claws |
| 20 | **Coves & sea stacks** (W and E headlands) | W −64..−50, E 50..57 | −1.5..13 | Wild and elemental: waves crashing on rock, wind |
| 21 | **Pier shack** (v6.1: gangway + door off the main pier's west side; `DOOR_PierShack` (−2.201, 0.34, −26.059)) | −5.5..−1.39 | −28.5..−24.5 | Small and private: boards creaking over water, a latch, the pier noise muffled |
| 22 | **PSY-CORP rig** (v6.1, on the horizon beyond the whale band) | −7.2..11.1 | −259.5..−220.8 | Cold and watchful: a far-off industrial hum, a slow beacon, something being studied |

Notes
- v6.1: zone 7 is now the **Grey Harbour Arcade** (the quay building). The plaza building (zone 8) is the only Grey Harbour Tavern; its interior music box is `int_tavern = [0.0, 1.65, 38.2, 9.8, 3.3, 7.4, 3]` (room coordinates, see `../interiors/glb/INT_TAVERN.json`). There is no W1 arcade pier/pavilion.
- Zones 21–22 are new in v6.1; the rig zone is only for a distant layer, so give it the lowest priority.
- The Bureau of Sand's root is at Godot (46.8, −0.231, 32.6), and its doorway faces the bench path.
- Water is at y −1.7, and the deck and quay top are at y 0.

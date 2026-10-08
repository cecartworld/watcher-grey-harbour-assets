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
| 7 | **Tavern** (quay TAVERN and its timber canopy) | −18.6..−8.5 | 24.8..34.7 | Warm, convivial and a bit rowdy: fiddle, clinking mugs, laughter behind glass |
| 8 | **Plaza / Ship Chandler** (godot-pier's plaza "Grey Harbour Tavern") | −6.7..6.5 | 25.5..42.2 | Civic and market-ish: notice board, anchor, steady footfall |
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

Notes
- There is no Arcade building in v5/v6, so it has no zone (`interiors/DESIGN.md` covers it).
- The Bureau of Sand's root is at Godot (46.8, −0.231, 32.6), and its doorway faces the bench path.
- Water is at y −1.7, and the deck and quay top are at y 0.

# Grey Harbour: game scope (what's playable vs look-only)
CEC can change any row. "Look-only" = Look at / Talk to lines, no walking out or entering.

## Piers (sketch: 5 piers) — 3 accessible
| # | Pier | Status | Why | Built in v6? |
|---|------|--------|-----|--------------|
| 1 | First pier (first Watcher encounter; Pier Library on the beach beside it) | **Accessible** | Act 1 first encounter | No → reserved `PIER_SLOT_E1` (x 15.5) |
| 2 | Market pier | Look-only | Filler | Only in old godot-pier footprint (x 1.4–13.7) |
| 3 | Middle pier (Octopus Librarian underneath; pier telephone booth, pier shack) | **Accessible** | Library + hub | **Yes**: `PierMain` (x 0, z 16 → −46) |
| 4 | Fourth pier | Look-only | Filler | No → `PIER_SLOT_W1` (x −18) |
| 5 | Farthest pier ("another old telephone booth") | **Accessible** | Phone/Midnight Caller thread | No → `PIER_SLOT_W2` (x −33.5) |

Piers 1 and 5 need building later as **new layered scenes** from `pier_kit_v6.glb`. The landscape GLB stays unchanged.

## Buildings and places
| Place | Status | Notes |
|---|---|---|
| Beach (this room) | Playable room | Act 1 opening |
| Bureau of Sand (crab office, east end of beach) | **Enterable** (crab-scale interior/close-up) | Stays east (CEC decision). `GH_BUREAU_*` at (46.8, 0, 32.6) |
| Pier Library / Octopus Librarian (under middle pier) | **Enterable** | Soggy books, crabs at desks |
| Grey Harbour Arcade (Salvoltar) | **Enterable** | Interior exists: `interiors/glb/INT_ARCADE.glb` |
| Grey Harbour Tavern | **Enterable** | Interior exists: `interiors/glb/INT_TAVERN.glb` (MEAT Clown event) |
| Pier shack (middle pier) | **Enterable** | Door `DOOR_PierShack` |
| Beach telephone booth (with dead tree) | Interactive (use/answer at night), not a room | |
| Pier telephone booth(s) | Interactive | One is built on the middle pier (−0.9, 1.4, −1.6) |
| Whale belly | **Enterable** (Act 2, via canoe) | Separate room |
| Lighthouse | Look-only in Act 1 → reachable Act 2 (canoe to peninsula) | Built: `GH_LHTower` (−12.5, 0, −47) |
| Grey Harbour Times | Look-only (for now) | |
| Warehouse No. 3, back warehouse, chandlery front | Look-only | |
| Net sheds, bait sheds, coal shed, privy, cottage, lookout shed | Look-only | |
| Boathouse | Look-only (candidate for canoe start later) | |
| PSY-CORP sea lab / rig | Look-only (binoculars) | Horizon |
| Bureau of Sand **kiosk** on the plaza (7.4, 29.2) | Look-only | Duplicate of the Bureau. Treat as a "branch office" or hide later |

# Grey Harbour layout v3 (CEC, 16 Oct 2026)

Runtime only (`game/layout/layout_v3.gd`, `GHLayoutV3.apply` from `rooms/demo/demo_world.gd`). Ops' GLBs and Cornelius's audio are untouched. `GH_LAYOUT=0` turns it off. Test: `tests/test_layout_v3.gd`. Previews: `tests/preview_layout.gd`.

- **Lighthouse:** the tower, the GH_LH* parts and the NorthPeninsula move far west to about (-46, -42), well clear of the piers. A tower and mound collider is added. **Later:** this becomes an enterable tall lighthouse where a lighthouse keeper lives (rooms up the tower). Not built yet.
- **Bureau of Sand:** 2.5 ft (0.762 m) tall and sits 3 ft (0.91 m) east of the old wooden beach bench. The crabs, the lunch table, the clerks inside and the peek all scale with it. The old GH_COL_V5_Bureau_* hulls are disabled (not deleted) and replaced by one box.
- **Three piers:**
  - **Main pier:** the pier telephone booth and the Watcher.
  - **Market pier:** the Market branch.
  - **Library pier:** a new runtime pier at x 32.6, z -2.5..27.5, about 6 m (20 ft) from the Bureau and the closest pier to it. The **Pier Library** is underneath: the Octopus Librarian teaches little crabs there. For now it's a placeholder (a lantern-lit shelf and a sign).
  - The old five-pier hotspots are retired.
  - The two booths (pier and beach) are about 49 m apart.
- **Gulls:** the existing GullManager gets 4 deck spots and 2 scraps on the Library pier, plus 3 perches on the buoy. There are 4 standalone gulls.
- **Whale:** Ops' WhaleController band moves out to the horizon flanks, about 270–430 m from the PSY-CORP rig. A true mile is far past the fog and draw distance and would never be seen.
- **Buoy and Sirena:** a barnacled can buoy about 30 m (100 ft) off the Library pier's end, wide enough to sit on.
  - Sirena is a primitive placeholder: sea-foam skin, shoulder-length hair, a shell top and a light green tail. She sits propped on her arms and sings, with two gulls beside her.
  - She is there sometimes. `GH_SIRENA=1/0` forces it on or off.
  - Hooks: `set_clue(id, text)` / `take_clue()` (signal `clue_taken`), and `sing()`, which calls `HarbourAudio.make_sirena_song(buoy)`.

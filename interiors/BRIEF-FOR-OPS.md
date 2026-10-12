# Interiors build brief for Ops (from Watcher, 2 Oct 2026 PT). Priority: after v6.

Full design: /workspace/watcher-grey-harbour/interiors/DESIGN.md (plans, props, names, budgets). Refs: /workspace/watcher-grey-harbour/interiors/refs/ (README + contact sheets).
Please do ONE Blender job at a time, after v6. Put GLBs in /workspace/watcher-grey-harbour/interiors/glb/ (INT_<PLACE>.glb + INT_<PLACE>.json with empties in Godot coords, tri counts, collider list, 1 preview PNG).
Door positions are taken from the **v5 exterior** (v4 front builder offsets + GH_COL shells; v6 colliders match today). If v6 moves a front, move the door empties with it.
Author each room world-aligned (identity = sits inside its shell); the game loads it as a separate scene at a pocket offset with a fade.
Names: INT_<PLACE>_<Part>, emissives *_Glow, colliders COL_INT_<PLACE>_<what>-convcolonly, empties INT_<PLACE>_DoorIn (outside face) / _DoorOut (inside face) / _SpawnIn / _SpawnOut (facing = Blender +Y) / _Bounds / _NPC_<Role> / _IA_<Thing>.
Look: flat materials + vertex colour, lighting baked to vertex colour, ≤ 4 omni lights, ≤ 60 draw calls, Compatibility renderer.

## 1. INT_TAVERN (first) — plaza building (old Chandlery, fascia GREY HARBOUR TAVERN)
- Shell (v5): x −5.17..5.10, z 33.99..42.24, eaves y 6.98. Interior bounds: x −4.9..4.9, z 34.5..41.9, floor y 0. Ceiling 3.3 m, beams at 3.0.
- Door (v5): x 0.0, front face z ≈ 34.1, 1.15 × 2.35 m with top light, opens to the plaza (faces −Z). Shop windows x ±2.9 (2.3 × 1.85, sill 0.95) must read from inside.
- Empties: DoorIn (0,0,33.9), DoorOut (0,0,34.5), SpawnIn (0,0,35.7) facing +Z, SpawnOut (0,0,32.7) facing −Z.
- Layout: bar along the back (z ~39.6..40.2) with back bar; round + barrel tables in the middle; hearth + settle east; piano/musician west; kitchen door back-left; stairs back-right (decor).
- Must: bar + 6 stools, back bar + casks, 3 round + 2 barrel tables, ship's wheel + framed ship, 5 lanterns, NO HARPOONS ALLOWED INSIDE sign + harpoon rack, MEAT Clown Convention banner, MEAT Clown sandwich board + menu chalkboard (Groten prices), hearth, kitchen door, window curtains.
- Budget ≤ 50k tris. Refs: refs/tavern/ (Ep201, Ep64, Ep154).

## 2. INT_TIMES — Grey Harbour Times, quay front
- Shell (v5): x 8.22..17.54, z 26.31..34.69, eaves y 6.67. Interior bounds: x 8.95..17.35, z 26.85..34.45. Front office z 26.85..30.2 ceiling 3.0 m; press hall z 30.2..34.45 open to trusses, 5.6 m.
- Door (v5): x 15.4 (14.85..15.95), front face z ≈ 26.5, 1.1 × 2.15 m with top light, faces −Z (quay). Press window x 12.0 (2.2 × 1.5, sill 0.85); boarded windows at x 9.45 (front) and west wall z 30.4..31.5.
- Empties: DoorIn (15.4,0,26.4), DoorOut (15.4,0,26.85), SpawnIn (15.4,0,28.05) facing +Z, SpawnOut (15.4,0,25.2) facing −Z.
- Layout: front office (counter + half-glazed partition at z 30.2, opening x 12.0..13.4, flap x 15.0..16.4; reading stand, typewriter desk, phone, bundles by the door); press hall behind (flatbed press centre, type cases + Linotype west, paper stock + drying rack east, editor's roll-top desk).
- Must: flatbed press with pull lever (animated node), counter + partition, typewriter desk, reading stand + back-issue rack, editor's roll-top + candlestick phone, type cases, paper bundles, framed front pages wall.
- Budget ≤ 40k. No episode shows this interior (refs/times/: Ep135 masthead/hawker, Ep65 typewriter look).

## 3. ARCADE — exterior first (new), then INT_ARCADE (needs CEC's OK on the site)
- Proposed site: arcade pier + pavilion on PIER_SLOT_W1. Walkway x −19.39..−16.61 from the quay z 16.0 to z 6.0 (sea-wall opening x −20.15..−15.85). Pavilion shell x −23.2..−12.8, z −8.0..6.0, deck y 0, eaves ~5 m, front gable to the town (+Z) in CEC's refs/arcade/CEC-drive_Arcade_front.jpeg style (porch roof, glazed double doors, outlined THE GREY HARBOUR ARCADE sign, SALVOLTAR FORTUNES board), second lit sign on the east face. It uses the future berths BERTH_SlotW1_E/W; SE corner is ~0.2 m from LANE_West_Inner: please re-run your clearance check (nudge lane point (−10,−8) → (−9.5,−8) if needed).
- Fallback if CEC says no new exterior: the quay "TAVERN" building (x −18.5..−9.3, z 26.4..34.7, door x −15.5, z ≈ 26.5, faces −Z).
- Interior bounds: x −23.0..−13.0, z −7.8..5.8, floor y 0, ceiling 4.5 m to tie-beams, open trusses, clerestory windows above 3.2 m.
- Door: double 1.6 × 2.3 m at x −18.0 on the landward wall (z 6.0), faces +Z. Empties: DoorIn (−18,0,6.2), DoorOut (−18,0,5.8), SpawnIn (−18,0,4.6) facing −Z, SpawnOut (−18,0,7.4) facing +Z.
- Layout: checker aisle 2.2 m wide (x −19.1..−16.9) from the door to Salvoltar in an arched alcove on the far (sea) wall, velvet-rope queue down it; west: 3 skee-ball lanes (0.8 × 3.4), CLAWS R US crane, shell slot, orchestrion, popcorn; east: 3 mutoscopes, 3 magic-lantern cabinets, bagatelle + early pinball, grip tester, seagull carousel, prize counter; Groten exchange booth by the door; Salvoltar's 1 Groten cabinet beside the alcove; hanging blue whale + string bulbs overhead.
- Must: Salvoltar cabinet + figure, alcove + plaque, rope posts, 3 skee-ball lanes, crane, Groten booth, mutoscopes, lantern cabinets, bagatelle, pinball, string bulbs, door marquee.
- Budget ≤ 60k incl. Salvoltar (cabinet ≤ 4k, figure ≤ 6k).
- **Salvoltar = PLACEHOLDER (CEC will send a clear reference later).** Art: refs/salvoltar/SALVOLTAR_PLACEHOLDER_CONCEPT_SHEET.jpg (+ stills in refs/salvoltar/). Look: waist-up gentleman automaton, black bowler (Ep61 draws a top hat), slicked dark hair, pale face, waxed curled handlebar moustache, teal-blue suit, white shirt, gold/orange tie, long pale hands over a dark swirling crystal ball with a magenta-purple glow; no turban. Cabinet: tall carved wood booth, glazed upper case with a bell jar over the figure, cream/gilt "Salvoltar" plaque on the crest, INSERT GROTEN brass coin slot, round speaker grille, FORTUNE ticket slot + brass ticket printer.
- Make it swappable: glb/INT_ARCADE_Salvoltar_Cabinet.glb (cabinet, glass, bell jar, plaque, slots, orb stand, empty INT_ARCADE_Salvoltar_FigureMount) + glb/Salvoltar_Figure_PLACEHOLDER.glb (figure only, root at the mount, small rig: spine/neck/head/jaw/brow/eyelids/arms/hands; clips Sleep, Wake, Gaze, Speak, Dispense, Idle). Orb is a separate mesh on the cabinet (INT_ARCADE_Salvoltar_Orb_Glow). The Ep52 1 Groten cabinet is also Salvoltar and reuses the kit with its own figure (nice-to-have): `glb/INT_ARCADE_Salvoltar_1Groten_Cabinet.glb` + `glb/Salvoltar_1Groten_Figure_PLACEHOLDER.glb`.

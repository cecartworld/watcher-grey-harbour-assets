# v5 integration checkpoint (resume notes; box clock reads PT+3h)
Done (1 Oct): revenant hood/chin rebuilt (assets/revenant/revenant.glb); town.glb rebuilt from v5 expansion (Bureau excluded,
colliders -> town_colliders_v5.glb); main.gd deck box + wall-gap boxes removed (Ops' COL_V5_PierMain_* only); telephone-pole
ghost collider dropped; ramps start at the flight foot; scripts/bureau_of_sand.gd (crabs, lunch timer 90-180 s, Pinchley +3.5 s,
yield, peek <2.4 m / F7); townsfolk_manager + npc_controller (far-probe step, cloth grow); props/poles moved off v5 routes.
Tests passing: town_walk, market_pier, pier_shed, day_night, music_zones, stairs, townsfolk_v5 (900 s), bureau.
Todo: test_boardwalk (fails), autopilot shots, linux+web build, video, NOTES, Ops list, Cornelius bounds.
- [box 15:20] v5tour added to main.gd (--v5tour), capture running -> docs/v5
- [12:30 PT] hood crown capped (7535 tris), tour cams fixed (noon for bureau); dry runs OK in /tmp/v5t. Movie capture started.
## Resume 2 Oct (worker 2), box 15:18-
- Sailor lookout snag fixed (main.gd _stair_top_apron: sloped convex apron on GH_COL_StairTopLip): 12 climb assists -> 0
- townsfolk_manager: wait at the meeting point only if the partner's ETA <= max_wait_s (Gentleman's 4 wait timeouts -> 0, east_quay 5 -> 6 meets / 900 s)
- WomanBonnet_Boots hidden (heel poked through the back of the skirt)
- Revenant round 5: tools/blender/build_revenant.py: hood drapes (slumped crown, back hangs down the nape, deep folds, no beak), no face mesh (no chin/cut line), 4,190 tris; revenant.gd face_radius 0.32
- test_boardwalk passes now (1.9/2.0/2.3 s)
- Market pier vs piers_berths.json: NOT moved (overlaps BERTH_Main_E2 21 m2, BERTH_SlotE1_W 25 m2, PIER_SLOT_E1 by 0.09 m, LANE_East end)
- [12:44 PT] capture done: docs/v5/grey-harbour-v5-tour.mp4 + 11 shots
- [12:45 PT] NOTES v5 section inserted (backup /tmp/NOTES.pre_v5.md); tests running via /tmp/v5tests/run.sh
- [12:53 PT] tests all PASS (summary /tmp/v5tests/summary.txt; bureau needs --fixed-fps 60 --lunch_in=2). FOUND market_pier X1 was still 14.2 -> set 13.7 + ZONE_BOUNDS; PIER_SLOT check added to test_market_pier (PASS, 0.41 m). Next: exports
- [12:56 PT] exports done (Linux smoke OK), zips staged in /tmp/v5dist, NOTES tests+flaws updated; next: zip table + README + split
- [12:57 PT] dist rebuilt (round-3 set -> godot-pier-retired/dist-round3)

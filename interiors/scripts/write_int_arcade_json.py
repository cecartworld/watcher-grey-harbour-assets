"""Writes glb/INT_ARCADE.json from scripts/int_arcade_build.json, salvoltar_figure_build.json, int_arcade_doorcheck.json,
glb/INT_ARCADE_walker_report.json and the preview images."""
import json, os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
B = json.load(open(os.path.join(HERE, 'int_arcade_build.json'))); F = json.load(open(os.path.join(HERE, 'salvoltar_figure_build.json')))
D = json.load(open(os.path.join(HERE, 'int_arcade_doorcheck.json'))); WR = json.load(open(os.path.join(ROOT, 'glb', 'INT_ARCADE_walker_report.json')))
legs = {k: v for k, v in WR.items() if isinstance(v, dict) and 'pass' in v}
prev = {}
for s in ('', '_b', '_c', '_d', '_e', '_f', '_f_fortune', '_f_sleep'):
    a = np.asarray(Image.open(os.path.join(ROOT, 'glb', 'INT_ARCADE_preview%s.png' % s)).convert('L'), dtype=float) / 255
    prev['INT_ARCADE_preview%s.png' % s] = dict(median=round(float(np.median(a)), 3), p75=round(float(np.percentile(a, 75)), 3))
DX = B['measured']['door_centre_x']
J = dict(
 interior='INT_ARCADE', place='The Grey Harbour Arcade (Salvoltar centrepiece) - DESIGN.md (b), FALLBACK site: the quay building V4F_Tavern_Front / PF_Tavern_Body (x -18.5..-9.3, z 26.4..34.7), door facing -Z (the quay)',
 version='v1 (2 Oct 2026)',
 files=dict(glb='glb/INT_ARCADE.glb (room; cabinet and figure NOT included)', cabinet_glb='glb/INT_ARCADE_Salvoltar_Cabinet.glb (cabinet, glass, bell jar, plaque, slots, orb stand, orb, FigureMount; local space, front = +Z)',
            figure_glb='glb/Salvoltar_Figure_PLACEHOLDER.glb (figure only, root = mount/waist, 19-bone rig, 7 clips)', atlas='glb/INT_ARCADE_atlas.png (2048x1024; embedded in both GLBs too)',
            blend=['blend/INT_ARCADE.blend (room + cabinet in place + figure on the mount, for previews)', 'blend/Salvoltar_Figure_PLACEHOLDER.blend'],
            scripts='scripts/build_int_arcade.py (+ arcade_kit.py, int_arcade_atlas.py, build_salvoltar_figure.py; door check door_check_arcade.py; previews render_interior_v6.py + ink_v6_comp.py; this file write_int_arcade_json.py)',
            previews={'INT_ARCADE_preview.png': 'from the door down the checker aisle and queue to Salvoltar in the arched alcove; pinballs left, skee-ball right',
                      'INT_ARCADE_preview_b.png': 'Salvoltar cabinet 2 m out: bell jar, figure, orb, ticket printer, INSERT GROTEN plate',
                      'INT_ARCADE_preview_c.png': 'west side from the aisle: skee-ball lanes, CLAWS R US crane, IT IS ALL GONNA CHANGE poster, Salvoltar',
                      'INT_ARCADE_preview_d.png': 'east side: 3 mutoscopes, 3 magic lanterns, bagatelle, pinball, prize counter',
                      'INT_ARCADE_preview_e.png': 'from the alcove back to the door: GREY HARBOUR ARCADE bulb marquee, plank door, Groten booth, windows',
                      'INT_ARCADE_preview_f.png': 'figure close-up (Idle frame 0)', 'INT_ARCADE_preview_f_fortune.png': 'Fortune frame 165 (dispense: left hand out to the ticket side)',
                      'INT_ARCADE_preview_f_sleep.png': 'Sleep frame 0'},
            walker_report='glb/INT_ARCADE_walker_report.json', door_check='scripts/int_arcade_doorcheck.json', progress='PROGRESS.md'),
 coordinates='Godot world (x, y up, z), metres. World-aligned: identity transform = the room sits inside its exterior shell; the game adds its POCKET offset (PF_Tavern_Body is a solid box, so the room is a pocket like the others). Facing = the empty\'s Godot -Z (Blender +Y).',
 room=dict(inner_x=B['room']['x'], inner_z=B['room']['z'], size_m='%.1f x %.1f m inside, ceiling %.1f m (beams bottom %.1f)' % (B['room']['x'][1] - B['room']['x'][0], B['room']['z'][1] - B['room']['z'][0], B['room']['ceiling'], B['room']['beams']),
           front_wall_z=[B['room']['front_wall_outer_z'], B['room']['z'][0]], floor='plank floor + black/cream checker aisle x %s (0.44 m squares) from the door to z %s, purple runner on to the alcove' % (B['room']['aisle_x'], B['room']['aisle_checker_end_z']),
           alcove=B['room']['alcove'], walls='timber panelled dado 1.27 m, warm plaster above, 5 beams', front_openings='interior door (shut leaf, inside face of the Z-braced plank door) + transom; glazed window with bars; 2 boarded windows (boards with gaps over window cards)'),
 door_check=dict(measured_from='ray probes of the exported V4F_Tavern_Front in harbour-world-v6.blend (only exported nodes)', exterior_door_leaf_x=B['measured']['door_leaf_x'], door_centre_x=DX,
                 door_opening_top_y=B['measured']['door_opening_top'], transom_y=B['measured']['transom_y'], leaf_face_z='~26.80..26.84', lintel='y 2.15..2.47, x -16.07..-14.33', step='y 0..0.12, front edge z 26.39', hinge='east side (iron straps)',
                 brief_said='door at x -15.5, z ~26.5 (DESIGN.md fallback)', result='The brief value -15.5 comes from the hidden, unexported PF_TavernDoor (x -16.0..-15.0); the visible exported leaf is centred at x -15.215, so the interior door is shifted +0.285 m in x. Put the arcade door trigger at x -15.215.',
                 ray_check={k: v for k, v in D.items() if k.startswith('B_')}, verdict='interior opening rays hit the exterior leaf over x -15.73..-14.70 at y 0.3/1.0/1.5/2.0 (leaf -15.74..-14.69, 1 cm sampling); glazed window x -11.04..-10.06 and both boarded windows (x -13.17..-12.21, -17.59..-16.52) line up to 1 cm'),
 tris=dict(room=B['total'], room_by_mesh=B['vis_tris'], cabinet=B['cabinet_total'], cabinet_by_mesh=B['cabinet_tris'], figure=F['tris'], total_with_cabinet_and_figure=B['grand_total'], budget='<= 60k incl. cabinet <= 4k and figure <= 6k: OK'),
 draw_calls=dict(room=B['draw_calls'], cabinet=B['cabinet_draw_calls'], figure=1, total=B['draw_calls'] + B['cabinet_draw_calls'] + 1),
 materials={'INT_ARCADE_VC': 'vertex colour with the light baked in (most surfaces)', 'INT_ARCADE_Signs': 'atlas x vertex colour (all lettering); single-sided',
            'INT_ARCADE_Screen_Glow': 'atlas, emissive: magic-lantern screens, pinball backglasses, skee-ball scores, CLAWS R US sign + neon strip, shell-slot reels',
            'INT_ARCADE_Bulb_Glow': 'emissive warm: string bulbs (4 runs x 19), marquee border (38), skee-ball lamps', 'INT_ARCADE_Alcove_Glow': 'emissive purple panel in the alcove niche behind the cabinet',
            'INT_ARCADE_Glass': 'transparent (alpha 0.16 in the GLB): crane case, booth window, prize-counter glass, pinball/bagatelle glass tops', 'INT_ARCADE_WindowCard': 'emissive grey: the windows / transom seen from inside (day; set darker at night)',
            'INT_ARCADE_Collider': 'COL_* only (convcolonly, not drawn)',
            'cabinet: INT_ARCADE_Salvoltar_VC / _Signs / _Glass / _Backlight_Glow / _Orb_Glow': 'same roles; Orb_Glow is the purple emissive ball (separate node, pulse it)', 'figure: Salvoltar_Figure_VC': 'vertex colour, baked studio + purple orb underlight'},
 godot_setup=[
  'On every *_VC and *_Signs material: vertex_color_use_as_albedo = true, vertex_color_is_srgb = false; SHADING_MODE_UNSHADED (light is baked into COLOR_0). Use bake_gain 1.0 (same recipe as INT_TAVERN v3; try 0.8-0.9 if it reads too bright, never above 1.0).',
  '*_Glow materials: unshaded + emission; Screen_Glow uses the atlas as emission. The night boost in main.gd can scale them like the harbour glows.',
  '*_Glass: transparency alpha, cull disabled, no depth write (or depth prepass) so the bell jar and the cases do not hide what is inside.',
  'Instance glb/INT_ARCADE_Salvoltar_Cabinet.glb as a child of INT_ARCADE_Salvoltar_CabinetMount with an identity transform: its front (local +Z) then faces world -Z, toward the door (verified in Godot: FigureMount at (-15.215, 1.18, 34.0), orb at (-15.215, 1.2, 33.76)).',
  'Instance glb/Salvoltar_Figure_PLACEHOLDER.glb as a child of INT_ARCADE_Salvoltar_FigureMount with identity. Replacing the figure later = swap this one GLB; mount, orb and clip names stay.',
  'Add one purple OmniLight3D (no shadow, colour ~(0.62, 0.30, 0.95), range ~3 m, low energy) at INT_ARCADE_Salvoltar_Light_Orb (child of the cabinet) and pulse it with the orb emission; the purple pool on the floor is already baked.',
  'Optional: 2 low warm omni lights at INT_ARCADE_Light_Bulbs_W / _E for moving NPCs only (the room light is baked).',
  'Animated nodes: INT_ARCADE_Crane_Claw (origin at the trolley, move along X -17.9..-17.45 / Z 32.4..33.0 and drop ~0.35 m), INT_ARCADE_Mutoscope_Crank_0..2 (rotate about the Godot Z axis through the node origin = hub when the player cranks).'],
 cabinet=dict(B['cabinet'], size='1.1 x 0.9 x 2.75 m (to the crest top)', parts='plinth, carved base with corner columns and panels, round brass speaker grille, INSERT GROTEN plate (viewer\'s left), FORTUNE boss + ticket slot (viewer\'s right), brass ticket printer with paper roll and a hanging THE HIDDEN COVE ticket on the ledge, glazed case on 4 posts with purple velvet back + backlight, glass bell jar (r 0.38, wall + dome) with brass base ring and finial, velvet cushion, brass orb stand cup, cornice + arched carved crest, gilt "Salvoltar" plaque',
              nodes=['INT_ARCADE_Salvoltar_Cabinet (root)', 'INT_ARCADE_Salvoltar_Cabinet_Body', 'INT_ARCADE_Salvoltar_Cabinet_Signs', 'INT_ARCADE_Salvoltar_Cabinet_Glass', 'INT_ARCADE_Salvoltar_Backlight_Glow', 'INT_ARCADE_Salvoltar_Orb_Glow (sphere r 0.11, its own node)', 'INT_ARCADE_Salvoltar_FigureMount (empty, local (0, 1.18, 0))', 'INT_ARCADE_Salvoltar_Light_Orb (empty at the orb)']),
 figure=dict(file='glb/Salvoltar_Figure_PLACEHOLDER.glb', tris=F['tris'], bones=F['bones'], clips=F['clips'], local_space='origin = mount (waist), +Y up, faces +Z, figure\'s left = +X', orb_centre_local=F['orb_centre_local'], height_waist_to_hat_top=F['height_waist_to_hat_top'],
             look='PLACEHOLDER (DESIGN.md spec, Dali-like): black bowler with curled brim, slicked hair + sideburns, pale face, wide eyes, heavy arched brows, waxed handlebar moustache curling up past the cheeks + chin strip, teal suit, white shirt, gold tie, long pale spread hands over the orb. Rigid skinning (one bone per part).',
             godot_check=WR.get('_figure')),
 empties=B['empties'],
 npc_roles={'NPC_Cashier': 'inside the hollow Groten exchange booth, faces the aisle (-X): sells Groten / gives change', 'NPC_Captain': 'beside CLAWS R US (left of IA_Crane), plays the crane on a loop',
            'NPC_Kid_A': 'skee-ball lane A (on IA_SkeeBall_A: lane A is the kids\' lane; the player uses lane B, or A when the kid steps away)', 'NPC_Kid_B': 'watching / cheering between the lanes',
            'NPC_Queue_0..5': 'the queue down the aisle (0 = front, at the cabinet), alternating +/-0.25 m; shuffle forward every 20-30 s', 'YellowJacketMan': 'not placed (no orchestrion)'},
 interactions={'IA_Salvoltar': 'pay 2 Groten at INSERT GROTEN -> Wake -> Gaze (pulse the orb brighter) -> Speak (voice line) -> Dispense (ticket card UI) -> Idle; Sleep when nobody is near',
               'IA_GrotenExchange': 'buy Groten tokens', 'IA_SkeeBall_A/B': 'skee-ball mini-game (score box glow)', 'IA_Crane': 'CLAWS R US crane (claw node animates)', 'IA_ShellSlot': 'shell slot "gold rain" (nice-to-have)',
               'IA_Mutoscope_0..2': 'crank to watch THE SELKIE\'S FAREWELL / SIRENA SINGS / THE GALLEON RETURNS (cranks animate)', 'IA_Lantern_0..2': 'magic-lantern flip-books (whale / ship / lighthouse)',
               'IA_Pinball_A/B': 'PSY-CORP JELLY JOY pinball', 'IA_Bagatelle': 'bagatelle', 'IA_PrizeCounter': 'trade tickets for ships-in-bottles / Hidden Cove tickets', 'IA_GripTester': 'TEST YOUR NERVE'},
 colliders=dict(names=B['colliders'], count=len(B['colliders']), note='all boxes (-convcolonly); booth is 3 walls (hollow, the cashier stands inside); queue ropes are 2 thin boxes x +/-0.05 along z 29.5..31.9; machines on the east wall share one box per group'),
 music_zones={'int_arcade': dict(centre=[round((B['room']['x'][0] + B['room']['x'][1]) / 2, 3), 2.0, round((B['room']['z'][0] + B['room']['z'][1]) / 2, 3)], size=[round(B['room']['x'][1] - B['room']['x'][0], 3), 4.0, round(B['room']['z'][1] - B['room']['z'][0], 3)], priority=3),
              'int_arcade_salvoltar': dict(centre=[DX, 1.8, 33.4], size=[3.2, 3.6, 2.4], priority=4, note='near the cabinet: the Salvoltar theme over the arcade loop'), 'note': 'room coordinates; the game adds POCKET. INT_ARCADE_Bounds has the room box.'},
 must_haves={'Salvoltar cabinet + swappable figure': 'done (separate cabinet and figure GLBs, FigureMount, separate Orb_Glow)', 'arched alcove + gilt Salvoltar plaque + purple back-glow': 'done (pilasters + arch, plaque on the crest of the arch, purple velvet drapes + Alcove_Glow panel)',
             'velvet rope queue (8 posts)': 'CHANGED: 6 posts / 2 ropes per side (z 29.55..31.85). With 8 posts the ropes ran to 33.0 and sealed off the crane / shell-slot corner (walker test); the front of the queue stands free in front of the cabinet',
             'skee-ball x3': 'CUT to 2 lanes (A, B), as DESIGN.md allows for the quay-building fallback; each with ring target board (6 holes), 5-digit score box, two lamps, ball trough',
             'CLAWS R US crane': 'done (glass case, brass claw as its own node, ships-in-bottles, coin box, joystick, neon strip + glow header)', 'Groten exchange booth': 'done (cashier window with grille, coin trays, 1 GROTEN plate, EXCHANGE sign, hollow)',
             'mutoscopes x3': 'done (cast iron, hooded viewer, cranks as nodes, reel cards)', 'magic-lantern cabinets x3': 'done (glowing screens: whale / ship / lighthouse; static atlas frames, flip-book animation is the game\'s job)',
             'bagatelle': 'done', 'early pinball (PSY-CORP JELLY JOY)': 'done x2 (backglass_0/1)', 'string bulbs 4 runs + GREY HARBOUR ARCADE marquee': 'done (76 bulbs + 38 marquee bulbs)'},
 nice_to_haves={'shell slot': 'done', 'grip tester (TEST YOUR NERVE)': 'done', 'prize counter': 'done (ships-in-bottles, tickets, PRIZES - TICKETS sign)', 'BALTHAZAR': 'not done (the cabinet GLB can be reused with another figure)',
                'ghost orchestrion': 'not done', 'seagull carousel': 'not done (cut, as DESIGN.md says for the fallback room)', 'FARMER CORN popcorn': 'not done', 'hanging blue whale': 'not done', 'posters': 'IT IS ALL GONNA CHANGE! SALVOLTAR SAYS SO!, PSY-CORP JELLY JOY, house rules'},
 text_spelling=['Salvoltar (canon form, all plates)', 'GREY HARBOUR ARCADE', 'INSERT GROTEN', 'FORTUNE', '1 GROTEN', 'FORTUNES · 2 GROTEN', 'THE HIDDEN COVE', 'CLAWS R US', 'TEST YOUR NERVE', 'PSY-CORP JELLY JOY',
                "THE SELKIE'S FAREWELL", 'SIRENA SINGS', 'THE GALLEON RETURNS', 'IT IS ALL GONNA CHANGE! SALVOLTAR SAYS SO!', 'PRIZES · TICKETS', 'EXCHANGE', 'SKEE-BALL', '00350 / 00120 (scores)'],
 lighting_bake='per-corner bake in Blender, INT_TAVERN v3 bright recipe from the start: ambient (0.25, 0.245, 0.27) x AO x amb_gain 4.2, lights x light_gain 15 with falloff 1/(1+(d/0.85)^2), shadow rays, luminance-only tone, saturation 0.6, shell densified (edges > 0.45 m). %d light points: 16 string-bulb points (warm 2400 K-ish), 2 marquee, glazed window (cold, 4 points) + boarded-window slits + transom, skee-ball lamps and scores, lantern screens, backglasses, crane neon, shell slot, booth lamp, and Salvoltar\'s orb (purple k 0.9) + alcove back-glow + a purple floor tint in front of the cabinet. Cabinet baked in place with the room.' % B['lights'],
 preview_luminance=dict(prev, target='v6 street render median 0.255 / p75 0.344', note='wide room views a/c/d/e: median 0.28-0.44 (a touch brighter than the street; bake_gain 0.85-0.9 would match exactly); b/f are purple close-ups of the cabinet'),
 walker_test=dict(run='work/godot_int_test/test_arcade_walker.gd (Godot 4.7 headless, capsule r 0.3 h 1.75, 1.4 m/s, colliders from the GLB; cabinet + figure GLBs instanced on their mounts)', collision_shapes_imported=WR['collision_shapes'],
                  passed='%d/%d' % (sum(v['pass'] for v in legs.values()), len(legs)), legs=legs, cabinet_check=WR.get('_cabinet'), figure_check=WR.get('_figure')),
 not_done=['NPC models / animations (roles and spots only)', 'BALTHAZAR, orchestrion, carousel, popcorn cart, hanging whale, third skee-ball lane', 'no door trigger in godot-pier yet: put it at x -15.215 (not -15.5)',
           'ink pass is the game\'s shader, not baked', 'magic-lantern / mutoscope flip-book animation and skee-ball / crane / pinball mini-games are game-side', 'pinball and bagatelle playfields read very dark under the glass in the previews',
           'figure is a PLACEHOLDER with rigid skinning (no deformation at the joints); waiting for CEC\'s reference', 'checked in Blender previews and a headless Godot walker test only, not in the running game'])
json.dump(J, open(os.path.join(ROOT, 'glb', 'INT_ARCADE.json'), 'w'), indent=1, ensure_ascii=False)
print('WROTE glb/INT_ARCADE.json', J['tris']['total_with_cabinet_and_figure'], J['walker_test']['passed'], json.dumps(prev))

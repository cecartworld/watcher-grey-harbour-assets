import json, os
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
jpath=os.path.join(ROOT,'glb','INT_TAVERN.json')
d=json.load(open(jpath))
B=json.load(open(os.path.join(ROOT,'scripts','int_tavern_build.json')))
P=json.load(open(os.path.join(ROOT,'scripts','patrons.json')))
d['version']='v4 - chairs as nodes, seated patrons, EVENT_MeatClown group, amber lanterns, MEAT Clown spelling (8 Oct 2026 PT)'
d['tris']={
  'per_node': B.get('vis_tris',{}),
  'total_visual': B.get('total'),
  'budget': 50000,
  'note': 'v4: chairs/stools own nodes; EVENT meshes baked into the room GLB; patron/attendee characters are separate GLBs (see patrons.json)',
  'character_glb_tris': {k:v['tris'] for k,v in P.items()},
}
d['draw_calls']=B.get('draw_calls')
d['chairs']=B.get('chairs')
d['seats']=B.get('seats')
d['patrons_file']='glb/patrons.json'
d['event_meat_clown']={
  'group':'EVENT_MeatClown',
  'nodes':B.get('event_nodes'),
  'hide_rule':'Watcher default tavern hides names containing MeatClown / Convention / Banner (tavern-scoped)',
  'default_sign':'INT_TAVERN_Sign_Default (hide while event active)',
  'keep_visible_by_default':['menu chalkboard','A-frame sandwich board (MEAT Clown presents Angel Wings)'],
  'hide_regulars_during_event':['OldJory','Silas','Ned','Barnaby','DozyDan'],
  'keep_during_event':['Hook','Peg'],
  'attendees':['Brisket','Saveloy','Chuckles','Gristle','Mortadella'],
  'collider_note':'Hidden EVENT nodes still collide unless process_mode DISABLED / CollisionShape disabled; disable each hidden patron COL_* box too',
  'flags':{'flyer_found':'meat_clown_flyer_found','event_active':'meat_clown_event_active','event_seen':'meat_clown_event_seen'},
}
d['seat_convention']='Seat empty +Z = model front; instance patron GLB with identity under the seat so +Z faces the table (~15 cm off edge). Older NPC/IA empties still use -Z as forward.'
d['lantern_glow']='Warm amber: M_LGLOW (1.0, 0.45, 0.12) strength 1.3; glow mesh VC (1.0, 0.55, 0.2)'
d['text_spelling']='MEAT Clown (MEAT capitals, Clown title case); Grey Harbour Tavern; Groten; font Crimson Text (Bold / Italic)'
# refresh must_haves spelling keys if present
mh=d.get('must_haves')
if isinstance(mh, dict):
    for k in list(mh.keys()):
        nk=k.replace('MEAT CLOWN','MEAT Clown').replace('Meat Clown','MEAT Clown')
        if nk!=k: mh[nk]=mh.pop(k)
try:
    w=json.load(open(os.path.join(ROOT,'glb','INT_TAVERN_walker_report.json')))
    d['walker_test']={
        'run':'work/godot_int_test/test_tavern_walker_v4.gd (two-state: default + event, patrons instanced)',
        'report':w,
        'all_pass':w.get('all_pass'),
    }
except Exception as e:
    d['walker_test']={'note':f'walker report missing: {e}'}
d['not_done']=[
  'in-Godot clip playback of character NLA tracks not verified in the running game',
  'INT_TAVERN_NPC_MeatClown empty left at room root on purpose (stable path; name rule hides it)',
  "ink pass is the game's shader, not baked",
  'no ambient sound or particle smoke',
]
d['files']=d.get('files') or {}
d['files'].update({
  'glb':'glb/INT_TAVERN.glb',
  'atlas':'glb/INT_TAVERN_signs_atlas.png',
  'patrons':'glb/patrons.json',
  'chars':'glb/chars/',
  'flyer':'glb/MeatClown_Flyer_Beach.glb',
  'previews':[
    'glb/INT_TAVERN_preview_default_patrons.png','glb/INT_TAVERN_preview_default_patrons_b.png',
    'glb/INT_TAVERN_preview_event.png','glb/INT_TAVERN_preview_event_b.png',
    'glb/INT_TAVERN_topdown_chairs.png','glb/MeatClown_Flyer_Beach_preview.png',
  ],
})
json.dump(d, open(jpath,'w'), indent=2)
print('patched', jpath, 'tris', B.get('total'), 'chairs', len(B.get('chairs',{})), 'seats', len(B.get('seats',{})))

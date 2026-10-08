#!/bin/bash
set -e
I=/workspace/watcher-grey-harbour/interiors
B=/workspace/tools/blender/current/blender
G=/workspace/tools/godot/godot
W=$I/work/run_when_free.sh
cd $I
log(){ echo "[$(TZ=America/Los_Angeles date +%H:%M)] $*"; }
PT(){ TZ=America/Los_Angeles date +%H:%M; }

log "1 times atlas"
$W python3 scripts/int_times_atlas.py > work/times_atlas_oct8.log 2>&1
grep -E "wrote|Wrote|atlas|MEAT" work/times_atlas_oct8.log | head -5 || true

log "2 times rebuild"
$W $B -b -t 2 --factory-startup --python scripts/build_int_times.py > work/times_build_oct8.log 2>&1
grep -E "TRIS|Error|Traceback" work/times_build_oct8.log | tail -5

log "3 salvoltar v3 hair"
$W $B -b -t 2 --factory-startup --python scripts/build_salvoltar_figure.py > work/salv_v3.log 2>&1
grep -E "TRIS|Error|Traceback|bones|SALV" work/salv_v3.log | tail -8

log "4 arcade rebuild"
$W $B -b -t 2 --factory-startup --python scripts/build_int_arcade.py > work/arcade_build_oct8.log 2>&1
grep -E "TRIS|Error|Traceback|DRAW" work/arcade_build_oct8.log | tail -8
$W python3 scripts/write_int_arcade_json.py > work/arcade_json_oct8.log 2>&1 || true

log "5 tavern rebuild (Peg face + EVENT)"
$W $B -b -t 2 --factory-startup --python scripts/build_int_tavern.py > work/tavern_build_oct8.log 2>&1
grep -E "TRIS|Error|Traceback|DRAW|COLS|EMPT" work/tavern_build_oct8.log | tail -10

log "6 seat patrons"
$W $B -b -t 2 blend/INT_TAVERN.blend --python scripts/seat_patrons.py > work/seat_oct8.log 2>&1
grep -E "SEATED|Error|Traceback" work/seat_oct8.log | tail -5
cp -f scripts/patrons.json glb/patrons.json

log "7 tavern previews"
bash work/tavern_previews.sh > work/tavern_previews.log 2>&1
tail -6 work/tavern_previews.log

log "8 arcade previews"
bash work/arc_v2_prev.sh > work/arcade_previews_oct8.log 2>&1
tail -8 work/arcade_previews_oct8.log

log "9 flyer beach preview"
$W $B -b -t 2 --factory-startup --python scripts/render_flyer_beach.py > work/flyer_beach.log 2>&1
grep -E "FLYER_|Error|Traceback" work/flyer_beach.log | tail -5

log "10 godot assets + import"
T=$I/work/godot_int_test
mkdir -p $T/assets/chars
cp -f glb/INT_TAVERN.glb glb/INT_TAVERN_signs_atlas.png $T/assets/ || true
cp -f glb/INT_TIMES.glb glb/INT_TIMES_atlas.png $T/assets/ || true
cp -f glb/INT_ARCADE.glb glb/INT_ARCADE_atlas.png glb/INT_ARCADE_Salvoltar_Cabinet.glb glb/Salvoltar_Figure_PLACEHOLDER.glb $T/assets/ || true
cp -f glb/chars/*.glb $T/assets/chars/
cd $T
$W $G --headless --path . --import > import_oct8.log 2>&1 || true

log "11 tavern walker v4 (two-state)"
$W timeout 900 $G --headless --path . --script test_tavern_walker_v4.gd > run_tav_v4.log 2>&1 || true
grep -E "TAVWALK4|Error|SCRIPT ERROR" run_tav_v4.log | tail -10
cp -f tavern_walker_report.json $I/glb/INT_TAVERN_walker_report.json || true

log "12 arcade walker"
$W timeout 600 $G --headless --path . --script test_arcade_walker.gd > run_arc_oct8.log 2>&1 || true
python3 -c "import json;d=json.load(open('arcade_walker_report.json'));print(sum(1 for v in d.values() if isinstance(v,dict) and v.get('pass')),'/',sum(1 for v in d.values() if isinstance(v,dict)))" 2>/dev/null || grep -o '"pass":[a-z]*' run_arc_oct8.log | sort | uniq -c
cp -f arcade_walker_report.json $I/glb/INT_ARCADE_walker_report.json || true

log "13 times walker"
$W timeout 600 $G --headless --path . --script test_times_walker.gd > run_times_oct8.log 2>&1 || true
python3 -c "import json;d=json.load(open('times_walker_report.json'));print(sum(1 for v in d.values() if isinstance(v,dict) and v.get('pass')),'/',sum(1 for v in d.values() if isinstance(v,dict)))" 2>/dev/null || true
cp -f times_walker_report.json $I/glb/INT_TIMES_walker_report.json || true

cd $I
log "14 patch INT_TAVERN.json + flyer json"
python3 scripts/patch_tavern_json_oct8.py
python3 - <<'PY'
import json, os
I='/workspace/watcher-grey-harbour/interiors'
fb=json.load(open(I+'/scripts/flyer_build.json'))
out={
  "item":"MeatClown_Flyer_Beach",
  "spelling":"MEAT Clown",
  "files":{"glb":"glb/MeatClown_Flyer_Beach.glb","inspect":"glb/MeatClown_Flyer_inspect.png","world":"glb/MeatClown_Flyer_world.png","preview":"glb/MeatClown_Flyer_Beach_preview.png"},
  "tris":fb.get("tris"),
  "spots_godot":fb.get("spots_godot"),
  "interact":fb.get("interact"),
  "flags":{"found":"meat_clown_flyer_found","event_active":"meat_clown_event_active","event_seen":"meat_clown_event_seen"},
  "note":fb.get("note"),
}
json.dump(out, open(I+'/glb/MeatClown_Flyer_Beach.json','w'), indent=2)
print('flyer json ok')
PY

log "15 PROGRESS"
python3 - <<'PY'
from pathlib import Path
import json, os
I=Path('/workspace/watcher-grey-harbour/interiors')
pt=os.popen("TZ=America/Los_Angeles date '+%H:%M'").read().strip()
lines=[]
def grab(log, keys):
    p=I/'work'/log
    if not p.exists(): return '?'
    t=p.read_text(errors='replace')
    for ln in reversed(t.splitlines()):
        if any(k in ln for k in keys): return ln.strip()[:160]
    return '?'
tav=grab('tavern_build_oct8.log',['TRIS'])
arc=grab('arcade_build_oct8.log',['TRIS'])
salv=grab('salv_v3.log',['TRIS','tris','bones'])
seat=grab('seat_oct8.log',['SEATED'])
try:
    w=json.load(open(I/'glb'/'INT_TAVERN_walker_report.json'))
    ws=f"default {w.get('default',{}).get('_summary')} event {w.get('event',{}).get('_summary')} all={w.get('all_pass')}"
except Exception as e: ws=str(e)
try:
    a=json.load(open(I/'glb'/'INT_ARCADE_walker_report.json'))
    ap=sum(1 for v in a.values() if isinstance(v,dict) and v.get('pass'))
    at=sum(1 for v in a.values() if isinstance(v,dict))
    aw=f"{ap}/{at}"
except Exception as e: aw=str(e)
entry=f"""
## {pt} PT — Oct 8 finish pass (tavern EVENT/patrons, flyer, arcade playfields, Salvoltar hair, spelling)
- Times atlas + GLB regenerated (headline spelling → "MEAT Clown Convention Comes to Town").
- Salvoltar figure v3: hair back-shell keep p.z < -0.35 (no side ring). {salv}
- Arcade rebuilt (playfield winding faces up). {arc}. Walker {aw}.
- Tavern rebuilt (Peg seat +Z faces room). {tav}. Patrons re-seated: {seat}.
- Two-state walker: {ws}.
- Flyer beach preview: glb/MeatClown_Flyer_Beach_preview.png; JSON glb/MeatClown_Flyer_Beach.json; NOTES trigger flags documented.
- Spelling sweep outside work/ and godot-pier: MEAT Clown. EVENT_MeatClown node names kept (hide rule).
- Previews: INT_TAVERN_preview_default_patrons{{,_b}}, _event{{,_b}}, INT_TAVERN_topdown_chairs (earlier), arcade d/playfields/f/salvoltar_face/f_fortune, MeatClown_Flyer_Beach_preview.
"""
prog=I/'PROGRESS.md'
prog.write_text(prog.read_text()+entry)
print(entry)
PY

log "ALLDONE"

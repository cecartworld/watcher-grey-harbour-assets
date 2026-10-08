# td.sh NAME BLEND HIDE YCAM TITLE [extra_seats.json]
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
$W $B -b -t 2 $2 -P scripts/render_topdown.py -- $I/work/topdown/$1_raw.png 1400 "$3" $4 2>&1 | grep TOPDOWN
$W $B -b -t 2 $2 -P scripts/chair_verify.py -- $I/work/topdown/$1_chair_verify.json 2>&1 | grep CHAIRS
python3 - $1 $6 <<'P'
import json, sys
n = sys.argv[1]; V = json.load(open('work/topdown/%s_chair_verify.json' % n))
S = [dict(name=r['name'], x=r['origin_godot'][0], z=r['origin_godot'][2], fx=r['faces_godot'][0], fz=r['faces_godot'][1]) for r in V]
if len(sys.argv) > 2: S += json.load(open(sys.argv[2]))
json.dump(S, open('work/topdown/%s_seats.json' % n, 'w'))
P
python3 scripts/annotate_topdown.py work/topdown/$1_raw.png glb/$1_topdown_chairs.png "$5" work/topdown/$1_seats.json

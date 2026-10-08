#!/bin/bash
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
while pgrep -f times_pipeline.sh >/dev/null; do sleep 5; done
r(){ echo "[$(date +%T)] $1"; $W $B -b -t 2 blend/INT_TIMES.blend --python scripts/render_interior_v6.py -- $I/glb/$1 $2 $3 960 540 0.015 > work/times_prev_$1.log 2>&1; ls -la glb/$1; }
r INT_TIMES_preview.png 15.0,1.6,27.15,12.2,1.3,30.2 17
r INT_TIMES_preview_b.png 12.7,1.7,30.45,16.5,1.3,33.5 16
r INT_TIMES_preview_c.png 16.2,1.7,33.6,11.5,1.9,30.0 16
r INT_TIMES_preview_d.png 12.2,1.55,28.9,8.95,1.5,28.4 18
r INT_TIMES_preview_e.png 9.7,1.7,33.3,15.5,1.3,31.0 16
echo done

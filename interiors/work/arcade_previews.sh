#!/bin/bash
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
r(){ echo "[$(date +%T)] $1"; $W $B -b -t 2 blend/INT_ARCADE.blend --python scripts/render_interior_v6.py -- $I/glb/$1 $2 $3 960 540 0.015 > work/arcade_prev_$1.log 2>&1; ls -la glb/$1; grep -E "Error|Traceback" work/arcade_prev_$1.log; }
r INT_ARCADE_preview.png -14.915,1.6,27.4,-15.215,1.5,34.0 17
r INT_ARCADE_preview_b.png -14.615,1.55,31.9,-15.215,1.6,34.0 22
r INT_ARCADE_preview_c.png -13.6,1.7,28.0,-17.6,1.0,31.0 16
r INT_ARCADE_preview_d.png -14.0,1.7,28.4,-10.0,1.1,31.0 16
r INT_ARCADE_preview_e.png -15.715,1.7,33.0,-15.215,1.6,27.1 16
r INT_ARCADE_preview_f.png -15.215,1.75,32.9,-15.215,1.65,34.0 30
ANIM='Salvoltar_Figure_PLACEHOLDER:Salvoltar_Fortune:120' r INT_ARCADE_preview_f_fortune.png -15.215,1.75,32.9,-15.215,1.65,34.0 30
echo done

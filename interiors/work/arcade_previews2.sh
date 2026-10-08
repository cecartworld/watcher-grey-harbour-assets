#!/bin/bash
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
r(){ echo "[$(date +%T)] $1"; $W $B -b -t 2 blend/INT_ARCADE.blend --python scripts/render_interior_v6.py -- $I/glb/$1 $2 $3 960 540 0.015 > work/arcade_prev_$1.log 2>&1; ls -la glb/$1; grep -E "Error|Traceback" work/arcade_prev_$1.log; }
r INT_ARCADE_preview_c.png -14.3,1.7,28.6,-17.6,1.0,31.2 16
r INT_ARCADE_preview_d.png -12.6,1.7,28.2,-10.0,1.1,31.2 16
ANIM='Salvoltar_Figure_PLACEHOLDER:Salvoltar_Fortune:160' r INT_ARCADE_preview_f_fortune.png -15.215,1.7,32.5,-15.215,1.45,34.0 24
echo done

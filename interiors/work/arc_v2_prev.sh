#!/bin/bash
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
r(){ $W $B -b -t 2 blend/INT_ARCADE.blend --python scripts/render_interior_v6.py -- $I/glb/$1 $2 $3 960 540 0.015 > work/arcade_prev_$1.log 2>&1; ls glb/$1; grep -E "Error|Traceback" work/arcade_prev_$1.log; }
r INT_ARCADE_preview_d.png -12.6,1.7,28.2,-10.0,1.1,31.2 16
r INT_ARCADE_preview_playfields.png -12.9,1.75,28.9,-12.9,0.85,30.4 18
ANIM='Salvoltar_Figure_PLACEHOLDER:Salvoltar_Idle:0' r INT_ARCADE_preview_f.png -15.215,1.7,32.5,-15.215,1.45,34.0 24
ANIM='Salvoltar_Figure_PLACEHOLDER:Salvoltar_Gaze:30' r INT_ARCADE_preview_salvoltar_face.png -15.215,1.62,33.15,-15.215,1.55,34.0 26
ANIM='Salvoltar_Figure_PLACEHOLDER:Salvoltar_Fortune:160' r INT_ARCADE_preview_f_fortune.png -15.215,1.7,32.5,-15.215,1.45,34.0 24
echo ALLDONE

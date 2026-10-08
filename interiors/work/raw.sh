#!/bin/bash
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
RAW=1 $W $B -b -t 2 blend/INT_TAVERN.blend --python scripts/render_interior_v6.py -- $I/work/bright_sweep/tav_raw.png INT_TAVERN_Cam_Entrance 17 960 540 > work/bright_sweep/raw.log 2>&1
echo done

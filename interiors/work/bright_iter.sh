#!/bin/bash
# usage: bright_iter.sh <tavern|times> <tag> '<json override>'  -> scratch blend + Cam preview + raw exr in work/bright_sweep/
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
R=$1; T=$2; O=$3
if [ $R = tavern ]; then S=build_int_tavern.py; CAM="INT_TAVERN_Cam_Entrance 17"; else S=build_int_times.py; CAM="12.4,1.7,30.5,15.6,1.1,33.6 15"; fi
LOOK_OVERRIDE="$O" TEST_BLEND=/tmp/brt/${R}_${T}.blend $W $B -b -t 2 --factory-startup --python scripts/$S > work/bright_sweep/build_${R}_${T}.log 2>&1
$W $B -b -t 2 /tmp/brt/${R}_${T}.blend --python scripts/render_interior_v6.py -- $I/work/bright_sweep/${R}_$T.png $CAM 960 540 0.015 > /dev/null 2>&1
python3 - "$I/work/bright_sweep/${R}_$T.png" <<'PY'
import sys; from PIL import Image; import numpy as np
a=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(float)/255; L=a@[0.2126,0.7152,0.0722]
print(sys.argv[1].split('/')[-1], 'mean %.3f median %.3f p25 %.3f p75 %.3f p90 %.3f'%(L.mean(),np.median(L),*np.percentile(L,[25,75,90])))
PY

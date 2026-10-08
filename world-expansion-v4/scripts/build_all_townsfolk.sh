#!/bin/bash
# Build every townsperson GLB, ONE Blender job at a time (nice 15, 2 threads), then a 3-view check render of each.
cd "$(dirname "$0")/.." || exit 1
B=/workspace/tools/blender/current/blender
NAMES=${@:-"FishermanOilskin FishermanKnit SailorStriped DockWorker GentlemanTopHat WomanBonnet GirlPinafore BoyCap"}
for N in $NAMES; do
  nice -n 15 $B -b -t 2 --python-exit-code 1 -P scripts/build_townsperson.py -- $N $PWD/townsfolk/$N.glb > work/tp_$N.log 2>&1
  echo "$N build exit $? $(grep -E 'TRIS TOTAL|speed m/s' work/tp_$N.log | tr '\n' ' ')"
  nice -n 15 $B -b work/townsfolk_src/$N.blend -t 2 --factory-startup -P scripts/preview_townsperson.py -- $PWD/work/test/tp_$N.png 8 > work/tpv_$N.log 2>&1
  python3 -c "
from PIL import Image
ims=[Image.open('work/test/tp_${N}_%d.png'%k) for k in range(3)]
S=Image.new('RGB',(1080,540)); [S.paste(im,(360*k,0)) for k,im in enumerate(ims)]; S.save('work/test/tp_${N}.png')"
done

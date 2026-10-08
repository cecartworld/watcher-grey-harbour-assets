bash /workspace/watcher-grey-harbour/interiors/work/times_previews.sh
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
$W $B -b -t 2 blend/INT_TIMES.blend --python scripts/render_interior_v6.py -- $I/glb/INT_TIMES_preview_cam_entrance.png INT_TIMES_Cam_Entrance 17 960 540 0.015 > work/tc1.log 2>&1
$W $B -b -t 2 blend/INT_TIMES.blend --python scripts/render_interior_v6.py -- $I/glb/INT_TIMES_preview_cam_hall.png 16.9,2.2,30.7,11.0,1.3,33.2 16 960 540 0.015 > work/tc2.log 2>&1
echo ALLDONE

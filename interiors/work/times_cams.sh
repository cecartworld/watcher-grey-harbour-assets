I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
r(){ $W $B -b -t 2 blend/INT_TIMES.blend --python scripts/render_interior_v6.py -- $I/work/$1 $2 $3 640 360 0.015 > work/tc_$1.log 2>&1; }
r camhall_A.png 16.9,2.2,30.7,11.0,1.3,33.2 16
r camhall_C.png 16.95,2.45,33.95,11.3,1.2,30.8 16
r camhall_D.png 9.4,2.3,30.75,15.5,1.2,33.0 16
r times_entr_v3.png 14.98,1.6,27.3,14.0,1.45,30.6 17

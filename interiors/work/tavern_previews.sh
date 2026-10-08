#!/bin/bash
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
r(){ $W $B -b -t 2 blend/INT_TAVERN_preview_seated.blend --python scripts/render_interior_v6.py -- $I/glb/$1 $2 $3 960 540 0.015 > work/tv_$1.log 2>&1; ls glb/$1; grep -E "Error|Traceback" work/tv_$1.log; }
HIDE='EVENT_MeatClown' r INT_TAVERN_preview_default_patrons.png -0.065,1.65,35.2,-0.2,1.2,38.6 18
HIDE='EVENT_MeatClown' r INT_TAVERN_preview_default_patrons_b.png -3.6,1.7,39.4,0.6,1.1,37.0 18
HIDE='INT_TAVERN_Patron_(OldJory|Silas|Ned|Barnaby|DozyDan)|INT_TAVERN_Sign_Default' r INT_TAVERN_preview_event.png 2.6,1.7,36.2,-1.0,1.3,39.2 18
HIDE='INT_TAVERN_Patron_(OldJory|Silas|Ned|Barnaby|DozyDan)|INT_TAVERN_Sign_Default' r INT_TAVERN_preview_event_b.png -3.2,1.65,39.6,0.2,1.2,37.2 18
echo ALLDONE

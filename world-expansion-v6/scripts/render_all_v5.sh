#!/bin/bash
# Renders the v5 previews one at a time, each waiting for >3.6 GB available RAM.
cd "$(dirname "$0")/.." ; B=/workspace/tools/blender/current/blender ; R=scripts/render_preview_v5.py
waitram(){ while [ $(free -m | awk '/Mem:/{print $7}') -lt 3600 ]; do sleep 20; done; }
job(){ waitram; echo "== $(date +%T) $2"; nice -n 15 $B -b "$1" -t 2 --factory-startup -P $R -- "${@:2}" 2>&1 | grep -E "RENDERED|CAM_WORLD|Error|Traceback" ; }
[ -n "$ONLY" ] || ONLY="before after bext bcut chat group"
for j in $ONLY; do case $j in
 before) job ../world-expansion-v4/harbour-world-v4.blend PreviewCam_Water $PWD/preview-v5-pier-before.png 0.02 960 540 12 132 70 ;;
 after)  job harbour-world-v5.blend PreviewCam_Water $PWD/preview-v5-pier-after.png 0.02 960 540 12 132 70 ;;
 bext)   job harbour-world-v5.blend PreviewCam_BureauExt $PWD/preview-v5-bureau-exterior.png 0.0 960 540 16 12 8 0.3 cam_local=0.3,-1.9,0.47,0,0,0.42,40 closeup=4.0,0.06 ;;
 bcut)   job harbour-world-v5.blend PreviewCam_BureauCut $PWD/preview-v5-bureau-cutaway.png 0.0 960 540 16 12 5 1.0 cam_local=0.0,-0.4,0.8,0,-0.02,0.1,24 hide=BUREAU_Roof,BUREAU_FrontWall closeup=4.0,0.06 ;;
 bdoor)  job harbour-world-v5.blend PreviewCam_BureauDoor $PWD/preview-v5-bureau-doorway.png 0.0 960 540 16 121 8 0.3 cam_local=0.2,-1.5,0.33,-0.035,0,0.25,40 closeup=4.0,0.06 ;;
 blunch) job harbour-world-v5.blend PreviewCam_BureauLunch $PWD/preview-v5-bureau-lunch.png 0.0 960 540 16 361 10 0.3 cam_local=1.2,-1.75,0.36,0.5,-0.8,0.08,36 closeup=4.0,0.06 ;;
 pierclose) job harbour-world-v5.blend PreviewCam_PierJoint $PWD/preview-v5-pier-after-close.png 0.0 960 540 12 132 40 0.3 cam_world=4.6,-10.2,-0.7,-0.2,-15.6,-1.35,26 closeup=2.2,0.015 ;;
 chat)   job harbour-townsfolk-v5.blend PreviewCam_V5Chat $PWD/preview-v5-chat.png 0.02 960 540 12 12 40 ;;
 group)  job harbour-townsfolk-v5.blend PreviewCam_V5Group $PWD/preview-v5-group.png 0.02 960 540 12 12 40 ;;
esac; done
echo ALLDONE

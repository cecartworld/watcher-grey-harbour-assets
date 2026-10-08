#!/bin/bash
V6=/workspace/watcher-grey-harbour/world-expansion-v6; I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh
while pgrep -f chain_a.sh >/dev/null; do sleep 5; done
cd $V6
echo "[$(date +%T)] street before"; $W $B -b harbour-world-v6.blend -t 2 -P scripts/render_preview_v6.py -- PreviewCam_Street $V6/work/skyfog62/street_before.png > work/skyfog62/r_before.log 2>&1; ls -la work/skyfog62/street_before.png
echo "[$(date +%T)] fix"; $W $B -b harbour-world-v6.blend -t 2 -P scripts/sky_fog_fix_v62.py > work/skyfog62/fix.log 2>&1; grep SKYFOG\|GH_Sky work/skyfog62/fix.log
echo "[$(date +%T)] street after"; $W $B -b harbour-world-v6.blend -t 2 -P scripts/render_preview_v6.py -- PreviewCam_Street $V6/work/skyfog62/street_after.png > work/skyfog62/r_after.log 2>&1; ls -la work/skyfog62/street_after.png
echo "[$(date +%T)] done"

#!/bin/bash
# usage: bash animate_v2.sh <slot>
set -uxo pipefail
SLOT=${1:-mixamo}
. /workspace/venv/bin/activate
P=/workspace/watcher-grey-harbour/unimate-plan
W=$P/work
OUT=$P/results_v2/$SLOT
cd /workspace/unimate
export CHAR_PATH=$W/preprocess_out/Watcher_canonical.glb COND_PATH=$W/features_watcher/cond.npy
bash scripts/run_animate_motion.sh objaverse $OUT/single/motions $OUT/animated 2>&1 | tee $OUT/animate_single.log
EXP_MOT=$(find $OUT/expand -name '*.npy' -path '*motion*' | head -1 | xargs -r dirname)
[ -n "$EXP_MOT" ] && bash scripts/run_animate_motion.sh objaverse $EXP_MOT $OUT/animated_expand 2>&1 | tee $OUT/animate_expand.log
python /workspace/decode_positions.py $COND_PATH $OUT/positions $OUT/single/motions/*.npy $EXP_MOT/*.npy 2>&1 | tee $OUT/decode.log
echo ANIMATE_DONE

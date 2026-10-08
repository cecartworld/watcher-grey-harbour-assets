#!/bin/bash
# usage: bash run_v2.sh <slot>   (mixamo|objaverse)  -- same as session-1 run.sh, v2 prompts, results_v2 output
set -uxo pipefail
SLOT=${1:-mixamo}
. /workspace/venv/bin/activate
P=/workspace/watcher-grey-harbour/unimate-plan
W=$P/work
HF=/workspace/unimate/outputs/unimate_uniml3d_f60_v2
cd /workspace/unimate
python $P/stage_watcher_for_unimate.py $HF --slot $SLOT --device cuda
python - <<PY
import json
p = json.load(open('$P/watcher_prompts_v2.json'))
json.dump(p['single'], open('$W/test_cases_watcher_v2.json', 'w'), indent=1)
json.dump(p['expand'], open('$W/expand_cases_watcher_v2.json', 'w'), indent=1)
PY
rm -rf $W/exp_watcher_$SLOT; cp -a $W/exp_watcher $W/exp_watcher_$SLOT
EXP=$W/exp_watcher_$SLOT
OUT=$P/results_v2/$SLOT
mkdir -p $OUT
time python -m unimate.inference.sample --exp_dir $EXP --output_dir $OUT/single \
   --test_cases_json $W/test_cases_watcher_v2.json --num_repetitions 3 --seed 10 2>&1 | tee $OUT/sample_single.log
time python -m unimate.inference.sample --exp_dir $EXP --output_dir $OUT/expand \
   --test_cases_json $W/expand_cases_watcher_v2.json --num_repetitions 3 --seed 10 \
   --motion_expand --expand_overlap 10 2>&1 | tee $OUT/sample_expand.log
echo RUN_SAMPLE_DONE

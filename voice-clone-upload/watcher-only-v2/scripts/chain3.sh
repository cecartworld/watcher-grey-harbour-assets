#!/bin/bash
# one fresh process per batch; my jobs volunteer as first OOM victims; retry a killed batch (outputs are skip-if-exists)
cd /workspace/watcher-grey-harbour/voice-clone-upload/watcher-only-v2
echo 1000 > /proc/self/oom_score_adj
PY=/workspace/VoiceStudio/.venv/bin/python
export OMP_NUM_THREADS=4 MKL_NUM_THREADS=4
memwait() { while [ $(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo) -lt 3000 ]; do sleep 15; done; }
run() { for t in 1 2 3 4 5; do memwait; "$@" && return 0; echo "retry $t: $*"; sleep 30; done; return 1; }
for b in _work/batch_*.json; do
  echo "sep $b $(date +%T)"; run $PY scripts/s6_clean_clips.py sep Kim_Vocal_2.onnx $b >> _work/s6_sep3.log 2>&1 || { echo "sep failed $b"; exit 1; }
done
echo "df $(date +%T)"; run $PY scripts/s6_clean_clips.py df 20 _work/all_clips.json >> _work/s6_df.log 2>&1 || { echo "df failed"; exit 1; }
echo "s3 $(date +%T)"; AUD_DIR=$PWD/_work/clean TAG=_clean run $PY scripts/s3_score.py > _work/s3_score_clean.log 2>&1 || { echo "s3 failed"; exit 1; }
echo "chain done $(date +%T)"

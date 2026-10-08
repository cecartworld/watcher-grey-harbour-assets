#!/bin/bash
# one fresh process per batch of 20 clips; wait for >=3.5 GB MemAvailable before each heavy step
cd /workspace/watcher-grey-harbour/voice-clone-upload/watcher-only-v2
PY=/workspace/VoiceStudio/.venv/bin/python
export OMP_NUM_THREADS=4 MKL_NUM_THREADS=4
memwait() { while [ $(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo) -lt 3500 ]; do sleep 15; done; }
for b in _work/batch_*.json; do
  memwait; echo "sep $b $(date +%T)"
  $PY scripts/s6_clean_clips.py sep Kim_Vocal_2.onnx $b >> _work/s6_sep2.log 2>&1 || { echo "sep failed $b"; exit 1; }
done
memwait; echo "df $(date +%T)"
$PY scripts/s6_clean_clips.py df 20 _work/all_clips.json > _work/s6_df.log 2>&1 || { echo "df failed"; exit 1; }
memwait; echo "s3 $(date +%T)"
AUD_DIR=$PWD/_work/clean TAG=_clean $PY scripts/s3_score.py > _work/s3_score_clean.log 2>&1 || { echo "s3 failed"; exit 1; }
echo "chain done $(date +%T)"

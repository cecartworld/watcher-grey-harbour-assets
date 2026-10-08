#!/bin/bash
cd /workspace/watcher-grey-harbour/voice-clone-upload/watcher-only-v2
PY=/workspace/VoiceStudio/.venv/bin/python
while ! grep -q -E "^done sep|Traceback" _work/s6_sep.log; do sleep 20; done
grep -q Traceback _work/s6_sep.log && { echo "sep failed"; exit 1; }
$PY scripts/s6_clean_clips.py df 20 _work/all_clips.json > _work/s6_df.log 2>&1 || { echo "df failed"; exit 1; }
AUD_DIR=$PWD/_work/clean TAG=_clean $PY scripts/s3_score.py > _work/s3_score_clean.log 2>&1 || { echo "s3 failed"; exit 1; }
echo "chain done"

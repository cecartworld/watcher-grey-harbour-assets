#!/bin/bash
# Round 4: pockets_E again with whole-second segments (the 1.5 s first bar did not resize). Free HF Space, $0.
. /workspace/tools/pw-venv/bin/activate
export KIMODO_OUT=/workspace/watcher-grey-harbour/kimodo-test/pockets-v2/raw
cd /workspace/watcher-grey-harbour/kimodo-test/prep/space
while pgrep -f gen_pockets3.sh >/dev/null; do sleep 5; done
run(){ for a in 1 2; do python drive.py "$@" && return 0; echo "RETRY $1"; sleep 20; done; echo "FAILED $1"; }
run pockets_F "2|A man stands still with his arms relaxed at his sides." "2|The man slowly puts both hands into his coat pockets." "3|The man stands with both hands in his coat pockets, shoulders slumped."
echo ALL_DONE

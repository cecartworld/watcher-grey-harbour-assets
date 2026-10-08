#!/bin/bash
# Round 3: explicit 3-segment timelines (insert -> hold / walk) on NVIDIA's free official Kimodo HF Space. $0.
. /workspace/tools/pw-venv/bin/activate
export KIMODO_OUT=/workspace/watcher-grey-harbour/kimodo-test/pockets-v2/raw
cd /workspace/watcher-grey-harbour/kimodo-test/prep/space
run(){ for a in 1 2; do python drive.py "$@" && return 0; echo "RETRY $1"; sleep 20; done; echo "FAILED $1"; }
run pockets_E "1.5|A man stands still with his arms relaxed at his sides." "2|The man slowly puts both hands into his coat pockets." "3|The man stands with both hands in his coat pockets, shoulders slumped."
run walk_pockets_E "2|A man stands still with his arms relaxed at his sides." "2|The man slowly puts both hands into his coat pockets." "4|The man walks forward slowly with both hands in his coat pockets, slouching."
echo ALL_DONE

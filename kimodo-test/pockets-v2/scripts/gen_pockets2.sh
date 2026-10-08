#!/bin/bash
# Round 2 of pocket phrasings on NVIDIA's free official Kimodo HF Space. $0.
. /workspace/tools/pw-venv/bin/activate
export KIMODO_OUT=/workspace/watcher-grey-harbour/kimodo-test/pockets-v2/raw
cd /workspace/watcher-grey-harbour/kimodo-test/prep/space
run(){ for a in 1 2; do python drive.py "$@" && return 0; echo "RETRY $1"; sleep 20; done; echo "FAILED $1"; }
run pockets_D "2|A man stands still with his arms relaxed at his sides." "3|The man slowly slides both hands deep into the side pockets of his long coat and slouches."
run walk_pockets_C "6|A man walks slowly with his hands in his coat pockets."
run walk_pockets_D "2|A man walks slowly with his arms swinging." "5|The man keeps walking slowly, slides both hands into his side coat pockets and slouches."
echo ALL_DONE

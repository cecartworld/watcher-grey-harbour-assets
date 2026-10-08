#!/bin/bash
# Generate pocket motions on NVIDIA's free official Kimodo HF Space (nvidia-kimodo.hf.space). $0, no login.
. /workspace/tools/pw-venv/bin/activate
export KIMODO_OUT=/workspace/watcher-grey-harbour/kimodo-test/pockets-v2/raw
cd /workspace/watcher-grey-harbour/kimodo-test/prep/space
run(){ for a in 1 2; do python drive.py "$@" && return 0; echo "RETRY $1"; sleep 20; done; echo "FAILED $1"; }
run pockets_A "5|A man slowly slides both hands deep into his coat pockets and slouches."
run pockets_B "5|A person stands still, then slowly puts both hands into the front pockets of the coat, with the shoulders relaxed and slumped."
run pockets_C "5|A person feels cold and tucks both hands deep into the pockets, hunching the shoulders forward."
run walk_pockets_A "6|A person walks forward slowly with both hands in the pockets, shoulders slumped and leaning slightly forward."
run walk_pockets_B "3|A person walks forward slowly and puts both hands into the pockets." "4|A person keeps walking slowly with both hands deep in the pockets, slouching."
echo ALL_DONE

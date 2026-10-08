#!/bin/bash
# Round 6: G-style phrasing with a relaxed standing start. Free official Kimodo HF Space, $0.
. /workspace/tools/pw-venv/bin/activate
export KIMODO_OUT=/workspace/watcher-grey-harbour/kimodo-test/pockets-v2/raw
cd /workspace/watcher-grey-harbour/kimodo-test/prep/space
run(){ for a in 1 2; do python drive.py "$@" && return 0; echo "RETRY $1"; sleep 20; done; echo "FAILED $1"; }
run pockets_I "5|a person stands with their arms relaxed at their sides, then slowly puts both hands in their pockets and slouches."
run pockets_J "5|a person slowly puts both hands deep in their pockets and slouches."
echo ALL_DONE

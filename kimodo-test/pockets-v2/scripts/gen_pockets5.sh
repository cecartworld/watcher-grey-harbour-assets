#!/bin/bash
# Round 5: short HumanML-style phrasings. Free official Kimodo HF Space, $0.
. /workspace/tools/pw-venv/bin/activate
export KIMODO_OUT=/workspace/watcher-grey-harbour/kimodo-test/pockets-v2/raw
cd /workspace/watcher-grey-harbour/kimodo-test/prep/space
while pgrep -f gen_pockets4.sh >/dev/null; do sleep 5; done
run(){ for a in 1 2; do python drive.py "$@" && return 0; echo "RETRY $1"; sleep 20; done; echo "FAILED $1"; }
run pockets_G "4|a person puts both hands in their pockets."
run pockets_H "5|a person stands still, then slowly puts both hands into the front pockets of the coat and leans forward slightly."
echo ALL_DONE

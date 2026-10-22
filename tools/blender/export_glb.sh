#!/usr/bin/env bash
# QA-gated Godot GLB export. Usage: export_glb.sh <file.blend> <out.glb> [--profile game] [--strict]
# Runs qa_check.py first; exports with export_asset.py --preset godot only if QA has no errors
# (warnings allowed). --strict also blocks on warnings. FORCE=1 overrides a QA failure (logged).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BLENDER="${BLENDER:-/workspace/tools/blender/blender-4.5.14-linux-x64/blender}"
BLEND="${1:?blend file}"; OUT="${2:?out .glb}"; shift 2
PROFILE=game; STRICT=0
while [ $# -gt 0 ]; do case "$1" in --profile) PROFILE="$2"; shift 2;; --strict) STRICT=1; shift;; *) echo "unknown arg $1"; exit 2;; esac; done
QA_JSON="${OUT%.glb}.qa.json"; mkdir -p "$(dirname "$OUT")"
"$BLENDER" -b "$BLEND" --python "$HERE/qa_check.py" -- --profile "$PROFILE" 2>/dev/null | sed -n 's/^@@JSON@@//p' > "$QA_JSON"
VERDICT=$(python3 - "$QA_JSON" "$STRICT" <<'PY'
import json,sys
d=json.load(open(sys.argv[1])); strict=sys.argv[2]=="1"
for e in d.get("errors",[])+([d["error"]] if "error" in d else []): print("QA ERROR:",e,file=sys.stderr)
for w in d.get("warnings",[]): print("QA WARN: ",w,file=sys.stderr)
ok=d.get("ok") and d.get("pass") and not (strict and d.get("warnings"))
print("pass" if ok else "fail")
PY
)
echo "QA report: $QA_JSON ($VERDICT)"
if [ "$VERDICT" != pass ]; then
  if [ "${FORCE:-0}" = 1 ]; then echo "FORCE=1: exporting despite QA failure"; else echo "Export blocked by QA."; exit 1; fi
fi
"$BLENDER" -b "$BLEND" --python "$HERE/export_asset.py" -- --preset godot --out "$OUT" 2>/dev/null | sed -n 's/^@@JSON@@//p'

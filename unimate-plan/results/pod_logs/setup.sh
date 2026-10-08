#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
cd /workspace
nvidia-smi
df -h /workspace /
( apt-get update -q && apt-get install -y -q libxi6 libxrender1 libxkbcommon0 libsm6 libgl1 libxfixes3 libxxf86vm1 libegl1 libglu1-mesa ffmpeg rsync ) > /workspace/apt.log 2>&1 &
APT=$!
pip install -q uv "huggingface_hub[hf_xet]"
[ -d unimate ] || git clone https://github.com/Friedrich-M/UniMate unimate
cd unimate; git log --oneline -1
# checkpoint download in background
( hf download Linzhan/UniMate --include "unimate_uniml3d_f60_v2/*.json" "unimate_uniml3d_f60_v2/*.npy" "unimate_uniml3d_f60_v2/checkpoints/checkpoint_step_100000.pt" --local-dir outputs && hf download google/flan-t5-base && echo HF_DONE ) > /workspace/hf.log 2>&1 &
HFP=$!
uv venv -p 3.10 /workspace/venv
. /workspace/venv/bin/activate
uv pip install "setuptools<81" wheel
uv pip install -r requirements.txt --no-build-isolation --index-strategy unsafe-best-match
wait $APT || echo APT_FAILED
wait $HFP || echo HF_FAILED
cat > /usr/local/bin/blender <<'SHIM'
#!/bin/bash
# shim: emulate `blender -b -P script.py -- args` with pip bpy module
script=
while [ $# -gt 0 ]; do case "$1" in -b|--background|--factory-startup) shift;; -P|--python) script="$2"; shift 2;; --) break;; *) shift;; esac; done
exec python "$script" "$@"
SHIM
chmod +x /usr/local/bin/blender
python -c "import torch,bpy,transformers; print('torch',torch.__version__,torch.cuda.is_available(),'bpy',bpy.app.version_string,'tf',transformers.__version__)"
echo SETUP_DONE

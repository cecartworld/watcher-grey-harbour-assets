# UniMate → The Watcher: plan and feasibility check

Written 2 Oct 2026, ~1:30 PM PT. This is research and planning only. No project files were changed. Everything new is in `unimate-plan/`.

**Sources** (all facts below come from these files, read on 2 Oct 2026):
- Repo: https://github.com/Friedrich-M/UniMate. This is the link in your Gmail draft "For GrokBot" (2 Oct, 8:48 AM PT). I made a shallow clone of commit `2c5b384` (30 Sep 2026) at `/workspace/tools/unimate`.
- Paper: https://arxiv.org/abs/2609.05415. Project page: https://linzhanmou.com/unimate/
- Checkpoints and model card: https://huggingface.co/Linzhan/UniMate. Small copies of the README, LICENSE, config.json and dataset_stats.npy are in `/workspace/tools/unimate-hf`.
- The same draft has two other links I didn't look into: Google Vids and https://github.com/PxTicks/vlo.

---

## 1. What UniMate needs

| | What it needs (source) |
|---|---|
| **What it does** | A text-conditioned flow-matching transformer. You give it a rigged skeleton and an English motion description, and it outputs joint motion for that skeleton. No per-rig retraining is needed. (repo README; HF card) |
| **Skeleton input** | There is **no skeleton-only input**. A new rig has to be turned into a feature directory with `data_process/scripts/run_preprocess_char.sh`, and the rig **needs at least one animation clip** (HF card, "Limitations"). That step writes `cond.npy` (T-pose, parents, joint names, graph distances, spectral features, facing pair, scale), `motions/*.npz` (30 fps features) and `<name>_canonical.glb`. Input format is GLB, GLTF or FBX. A facing pair is set with `FACE_R` / `FACE_L`. |
| **Joint limits** | `unimate_uniml3d_f60_v2` (the recommended model) was trained on 5–70 joints and cannot sample more than 71. `unimate_mixamo_f60` works **only** on the single 22-joint Mixamo rig. |
| **Text prompt** | Describe the motion only. Every training caption starts with "An object…", and the skeleton decides what the character is (HF card). The text encoder is frozen `google/flan-t5-base`, fetched from the HF Hub on first use. Guidance scale defaults to 3.0. |
| **Output** | 60 frames at 30 fps, which is **2 s per sample**, saved as `.npy` with shape `(60, J, 12)`. Longer clips are made by chaining segments with `--motion_expand` (segments overlap, 10 frames by default). The repo also supports in-betweening (`--inbetween`) and joint-locked editing (`--motion_edit --keep_joints`). |
| **Software** | Python 3.10 conda env with `torch==2.5.1+cu124`, `transformers==5.16.1`, `bpy==4.0.0`, `torch-geometric`, `torchdiffeq`, the `Motion` git library and others (`requirements.txt`). Blender headless is used for export and animate. The repo was developed against Blender 3.2, and I ran preprocessing successfully with the box's Blender 4.5.14. |
| **Hardware** | The repo's sampling configs default to `device: "cuda"`, and the env is CUDA 12.4. The docs don't state a minimum VRAM. The denoiser is 74.1M params (v2). Training used 8× H100 for about 22 h, but we don't need to train. The data-processing captioning and LLM stages need a GPU or API keys, but **we don't need them**, because `preprocess_char` uses the rule-based joint-name cleaner. |
| **Downloads** | v2 final checkpoint `checkpoint_step_100000.pt` = **1.19 GB**, plus a small config and stats file. flan-t5-base is roughly 1 GB more (my estimate). torch cu124 plus CUDA libraries are several GB. **None of these were downloaded.** |
| **License** | **Code: MIT.** **Weights: CC BY-NC 4.0 (non-commercial)**. The card says they are "released for non-commercial research use". The card also says it grants no rights in the training data: Truebones ZOO (commercial pack, provenance "unclear"), Adobe Mixamo terms, and Objaverse-XL (per-object licences, some non-commercial). The authors "make no warranty" that the generated motions are free of third-party rights. |
| **Maturity** | The README calls it "an early step… many motions and skeletons still fail". It also says "[TODO] We will release an official preprocessing pipeline for new (out-of-distribution) rigs by this week." Checkpoints are labelled "preview" (released 27 Sep 2026). |

## 2. The Watcher rig on disk, and how it maps

Files (all from 30 Sep):
- `3d-mpfb/watcher-mpfb.{blend,glb,fbx}`: the MPFB 2 character. The rest pose is an A-pose with relaxed hands baked in.
- `rig-walk/watcher-walk-anim.{glb,fbx}`: the same character plus 2 actions, `Watcher_Walk` (150 f at 24 fps = 6.25 s, root motion on `pelvis`) and `Watcher_WalkCycle_InPlace` (36 f).
- `rig-walk/watcher-walk.blend`: the full pier scene used for the 6-second vertical render `watcher-pier-walk.mp4` (1080×1920, 24 fps).

Skeleton (measured with `inspect_watcher_skeleton.py`, results in `watcher_skeleton.json`):
- **MPFB `game_engine` rig**, armature `Human.rig`, glTF skin `Human.rig_export`
- **53 joints**, one root `Root`, max depth 11, Unreal-mannequin-style names:
  `Root, pelvis, spine_01..03, neck_01, head, clavicle_l/r, upperarm_l/r, lowerarm_l/r, hand_l/r`, plus 15 finger bones per hand (`thumb/index/middle/ring/pinky_01..03_l/r`), plus `thigh_l/r, calf_l/r, foot_l/r, ball_l/r`
- 13 meshes (coat, buttons/flaps, knit collar, beanie, body, clothes, boots, eyes, hair and others)

**Feasibility check: I ran UniMate's own preprocessing on this rig, and it works** (CPU, about 9 s, log in `work/preprocess.log`):
```
PYTHONPATH=/workspace/tools/unimate-blender-pylibs \
/workspace/tools/blender/current/blender -b --factory-startup --python-use-system-env \
  -P /workspace/tools/unimate/data_process/mesh_animation/preprocess_char.py -- \
  --char_path=unimate-plan/work/Watcher.glb   # symlink -> rig-walk/watcher-walk-anim.glb (sets the object_type name "Watcher")
  --output_dir=unimate-plan/work/preprocess_out --face_r=thigh_r --face_l=thigh_l --formats=glb --keep_intermediate
```
What it produced:
- Motion-driven pruning took 53 joints down to **34**. It removed `Root` and the finger `_02`/`_03` bones, which are static in the walk. It kept `pelvis…head`, clavicles, arms, hands, five `*_01` finger stubs per hand, `thumb_02_l/r`, and the legs down to `ball_l/r`. Max depth is 9. Both numbers are well inside the v2 limits (71 joints, depth 19).
- Rule-based joint naming worked without an LLM: `pelvis→Pelvis, spine_0x→Spine, clavicle→Shoulder, upperarm→Upper Arm, lowerarm→Forearm, calf→Shin, ball→Toe, thigh→Thigh`, and so on (`watcher_clean_names_rule.json`).
- The facing pair is `thigh_r`/`thigh_l`, giving a canonical symmetric A-pose facing +Z (`work/preprocess_out/tpose/Watcher.png`). Scale factor is 0.772.
- Two 30 fps feature clips: `Watcher_Walk` (188 f) and `WalkCycle_InPlace` (45 f). These satisfy the "needs at least one clip" rule.
- `Watcher_canonical.glb`: the rig rebuilt to the canonical rest. Weights from the 19 removed bones were merged into their nearest kept parent.

Mapping notes:
- With the fingers pruned, the 22 core joints are the same set as the Mixamo 22-joint core (Hips/Spine×3/Neck/Head/Shoulder/Arm/ForeArm/Hand/UpLeg/Leg/Foot/ToeBase). `retarget_walk.py` already maps exactly these. That said, `unimate_mixamo_f60` can't be used directly on the Watcher, because it only samples the Mixamo rig itself. **Use `unimate_uniml3d_f60_v2`.**
- Optional A/B test: make a fingerless 22-joint export so the topology matches what the model saw most for humanoids. Fingers aren't animated anyway; the render keeps the build's fixed curl.

## 3. Pipeline: from text prompt to rendered Watcher shot

Steps 1–3 need a CUDA machine (§4). Everything else can run on this box.

0. **Licence decision first** (see §6).
1. **Environment** (GPU machine): `conda create -n unimate python=3.10`, then `pip install "setuptools<81"`, then `pip install -r requirements.txt --no-build-isolation`, then clone the repo.
2. **Model download** (about 1.2 GB plus T5):
   `hf download Linzhan/UniMate --include "unimate_uniml3d_f60_v2/*.json" "unimate_uniml3d_f60_v2/*.npy" "unimate_uniml3d_f60_v2/checkpoints/checkpoint_step_100000.pt" --local-dir outputs`
3. **Preprocess the rig**: done here (see §2). Copy `unimate-plan/work/preprocess_out/` to the GPU machine.
4. **Stage the Watcher as an inference dataset**: `python3 unimate-plan/stage_watcher_for_unimate.py outputs/unimate_uniml3d_f60_v2 [--slot mixamo|objaverse] [--device cuda|cpu]`. I wrote this script and ran it as a dry run against the small HF config and stats files. Why it's needed: the sampler only accepts `object_type`s that exist in a feature dataset with at least one clip (`sample.py::_known_object_types`). The script builds `features_watcher/` (cond.npy, motions, captions.json) and an `exp_watcher/config.json` copy whose `dataset_list` is just that slot, pointing at it. That means the multi-GB UniML3D features aren't needed. `max_joints`/`max_depth` are read from the saved config, so model shapes don't change. Per-dataset normalisation stats come from the run's `dataset_stats.npy`. **The slot trick is my own reading of the loader code. Nobody has run it against the model yet.**
5. **Generate** (prompts in `watcher_prompts.json`, keys `Watcher-<tag>`):
   - Quick tests: `python -m unimate.inference.sample --exp_dir work/exp_watcher --test_cases_json work/test_cases_watcher.json --num_repetitions 3 --seed 10`. This writes `samples/motions/*.npy` `(60,34,12)` and skeleton MP4s for quick review.
   - Full 6-s shot: `EXPAND_OVERLAP=10 bash scripts/run_sample_motion_expand.sh work/exp_watcher work/expand_cases_watcher.json`. Four segments give 60+3×50 = 210 frames, or 7.0 s at 30 fps.
   - If the walk drifts: use `--motion_edit --keep_joints` to lock the legs to the existing `Watcher_Walk` clip and regenerate only the upper body (for example the look-back). Or use `--inbetween` between two poses.
6. **Decode onto the rig**: `CHAR_PATH=…/Watcher_canonical.glb COND_PATH=…/features_watcher/cond.npy bash scripts/run_animate_motion.sh objaverse <motion.npy…> work/animated`. This gives an animated GLB/FBX. Decoding `.npy` imports `unimate.utils.motion_utils`, so run it inside the unimate env, for example on the GPU machine. Bring back the GLB.
7. **Retarget onto the real Watcher rig** (on the box): write `retarget_unimate.py` as a copy of `rig-walk/scripts/retarget_walk.py`.
   - Swap the BVH import for importing the UniMate GLB.
   - Use an identity bone MAP (same names: pelvis→pelvis and so on, 22 core bones).
   - Resample 30 fps to 24 fps: 6.25 s = 188 source frames → 150 frames.
   - Keep the existing foot-contact 2-bone IK and deck snap, the arm-abduction and arm-swing limits (protects the coat), the head pitch/roll damping, and the coat-skirt re-weighting.
   - Write action `Watcher_UniMate_<tag>` on `Human.rig`.

   I'm retargeting onto the original rig, rather than rendering `Watcher_canonical.glb`, because the original keeps the fingers, the Blender-only coat bump and the materials.
8. **Scene and render**: `build_pier_scene.py` (pier, fog, lantern, low-angle lead-dolly camera, EEVEE settings), then `blender -b <scene>.blend -s 1 -e 150 -a`, then `finish_video.sh` (H.264 1080×1920 at 24 fps, plus contact sheet). This is the same flow as `rig-walk/scripts/run_all.sh` steps 2–5, with step 1 replaced. Expect about 26 s per frame, or about 65 min for 150 frames, on this CPU box. Write output to a new folder such as `rig-walk-unimate/` so the 30 Sep render isn't overwritten.
9. **QA**: run the same checks as the 30 Sep shot (foot slide, sole penetration, framing bounds, face/eyes crops). Compare with the CMU walk.

## 4. GPU on this box: feasibility

- `nvidia-smi` is **not installed**. There are no `/dev/nvidia*` or `/dev/dri` devices, and `lspci` shows no GPU. **This box has no GPU.**
- Box resources: 8 CPU cores, 15 GB RAM (about 6 GB free), disk 126 GB with about **15 GB free (89% used)**.
- What works here, verified: UniMate preprocessing (§2), staging (§3.4), retarget and render (the existing pipeline is already CPU/EEVEE).
- UniMate sampling on CPU is *possible in principle but unsupported*. The code loads checkpoints with `map_location='cpu'`, T5 turns off autocast on CPU, and `sampling.device` is a config field (the staging script has `--device cpu`). But the env pins CUDA wheels, so CPU would need `torch==2.5.1` CPU wheels plus the other requirements. One sample is 100 flow steps × 2 (CFG) passes of a 74M model over 60×34 tokens. I'd guess tens of seconds to a few minutes per sample on 8 cores, but **I didn't measure this**. Total download would be about 2–3 GB, which fits in the free 15 GB, but I didn't install it per the size rule.
- **Recommendation**: do generation (steps 1–6) on any rented or cloud CUDA 12.x GPU. A small one should do for inference, though VRAM needs aren't documented. Do steps 7–9 here. A CPU-only trial on this box is the fallback if you approve about 3 GB of downloads.

## 5. Example motion prompts for the Watcher

These follow the card's "An object…, motion only" style. They're also in `watcher_prompts.json`.
1. **Slow pier walk**: "An object walks forward slowly with heavy steps, shoulders slightly hunched, arms hanging close to the body."
2. **Look over the shoulder**: "An object stands still, then slowly turns its head and upper body to look back over its right shoulder."
3. **Walk and stop**: "An object walks forward slowly, stops, and stands still with its head tilted slightly down."
4. **Slow turn-around**: "An object turns around slowly in place to face the opposite direction."
5. **Watchful idle**: "An object stands still, shifting its weight slightly from one leg to the other, head bowed."

Sequence for the 6-s shot (`--motion_expand`): walk, walk, slow to a stop, look back over right shoulder.

Keep arm motion small. The coat is skinned, not simulated, and big arm raises stretch the shoulders (`3d-mpfb/NOTES.md`).

## 6. Blockers and next step

**Blockers**
1. **Licence.** The weights are CC BY-NC 4.0, and the training data includes Truebones (provenance "unclear"), Mixamo and mixed Objaverse licences. That's fine for personal or research tests. It is **not cleared for a commercial film or game**. The current CMU-mocap walk is the commercial-safe path.
2. **No GPU on this box**, and the env is built for CUDA 12.4.
3. **Custom-rig sampling isn't an officially documented path yet.** The README's TODO says an official pipeline for new rigs is coming "this week". My single-skeleton slot staging works around this but hasn't been run against the model.
4. **Quality risk.** The authors say many motions fail. Clips are 2 s, so longer shots depend on stitching. Generated feet will need the existing IK and foot-lock cleanup.
5. **Disk.** 15 GB free. The full env plus checkpoint fits, but be careful about pulling the UniML3D dataset (not needed with the slot approach).

**Next step**

Decide on the licence question. If it's OK for tests, get a CUDA GPU session and run steps 1, 2, 4 and 5 with the five prompts (3 repetitions each). Review the skeleton MP4s, and bring the best `.npy` / animated GLB back to the box. Then I write `retarget_unimate.py` and render a test shot through the existing pier pipeline.

## Files in `unimate-plan/`
- `PLAN.md`: this document
- `inspect_watcher_skeleton.py`, `watcher_skeleton.json`: read-only GLB skeleton dump
- `watcher_clean_names_rule.json`: UniMate rule-based joint labels for all 53 bones
- `stage_watcher_for_unimate.py`, `watcher_prompts.json`: inference staging and prompts
- `work/Watcher.glb`: symlink to `rig-walk/watcher-walk-anim.glb`
- `work/preprocess_out/`: UniMate preprocessing output (cond.npy, motions/, Watcher_canonical.glb, T-pose PNG, export NPZs)
- `work/preprocess.log`
- `work/features_watcher/`, `work/exp_watcher/`: dry-run staging output. There's no checkpoint yet, so `checkpoints/` is absent.

Tools added outside the project:
- `/workspace/tools/unimate` (repo clone, 60 MB)
- `/workspace/tools/unimate-hf` (model card, licence, configs, stats; KB)
- `/workspace/tools/unimate-blender-pylibs` (loguru, tqdm, matplotlib, imageio, Motion lib for Blender's Python; 178 MB)

# Kimodo text-to-motion test for the Watcher (8 Oct 2026, 9:37–10:20 AM PT)

**Spend: $0.00. No Runpod pod was created.** Runpod balance was $9.2017 at 9:39 AM PT and still $9.2017 at 10:15 AM PT,
with 0 pods and $0/hr spend at both checks (`clientBalance` and `GET /v1/pods`).

## Why there was no paid pod (stop rule 1)
Kimodo's text encoder is LLM2Vec on top of **`meta-llama/Meta-Llama-3-8B-Instruct`**. That Hugging Face repo is **gated
("manual" approval)**. The Kimodo install docs say so directly (`docs/source/getting_started/installation.md`):
> "The Kimodo text encoder relies on the **gated** `meta-llama/Meta-Llama-3-8B-Instruct` model, which requires:
> Your HF account has been granted access to the model page. You provide a HF token for runtime"

The McGill LLM2Vec adapters (`McGill-NLP/LLM2Vec-Meta-Llama-3-8B-Instruct-mntp`, `…-mntp-supervised`, MIT, not gated) are only
LoRA adapters. Their `config.json` / `adapter_config.json` point at `meta-llama/Meta-Llama-3-8B-Instruct` as the base.
There's no HF token on the box (no `HF_TOKEN`, no `~/.cache/huggingface/token`). Ungated third-party Llama mirrors break
the "official HF/NVIDIA only" rule, so I didn't use them. A pod would have failed at the text-encoder step.

**What CEC would need to do to run Kimodo on our own GPU later:**
1. Sign in to huggingface.co, open https://huggingface.co/meta-llama/Meta-Llama-3-8B-Instruct and accept Meta's Llama 3
   licence form. Wait for "access granted".
2. Create a **read** token at https://huggingface.co/settings/tokens/new?tokenType=read and give it to the box as env `HF_TOKEN`.
3. Expected pod cost: about 16 GB Llama weights + 1.1 GB Kimodo + 0.34 GB adapters. Use 40 GB disk and ≥24 GB VRAM
   (Kimodo needs about 17 GB with the encoder on the GPU). On an RTX 6000 Ada at $0.84/hr, install, download and
   generation would take about 30–45 min, or **about $0.45–0.65**.

## What ran instead ($0): NVIDIA's own hosted Kimodo demo
NVIDIA runs an official, free Kimodo demo on Hugging Face: Space **`nvidia/Kimodo`** (https://nvidia-kimodo.hf.space, L40S GPU,
Apache-2.0 Space code). It serves **`nvidia/Kimodo-SOMA-RP-v1`** with NVIDIA's own copy of the Llama text encoder, and each
visit gets a 5-minute session. I drove it headless from the box with Playwright plus the box's Chrome
(`prep/space/drive.py`), with no login. For each prompt the script edited the timeline prompt(s), clicked Generate, and
downloaded the motion as Kimodo NPZ and BVH. I used the demo defaults: 1 sample, seed 42, 100 diffusion steps, CFG on,
foot-skate post-processing on. Generating a 6 s clip took about 6 s. Prompts are in `prompts.json`.
Caveats: this is v1, not v1.1 (same licence, slightly older weights). It's a shared public demo NVIDIA can change or take down.
The prompt text was sent to NVIDIA's Space.

## License findings (texts saved in `licenses/`)
- **Kimodo weights (`nvidia/Kimodo-SOMA-RP-v1` and `-v1.1`): NVIDIA Open Model License** (byte-identical LICENSE in both repos; neither repo is gated).
  - "Models are commercially usable." / "You are free to create and distribute Derivative Models." /
    "NVIDIA does not claim ownership to any outputs generated using the Models or Derivative Models."
  - §2.2: "…perpetual, worldwide, non-exclusive, no-charge, royalty-free, revocable (as stated in Section 2.1) license to publicly
    perform, publicly display, reproduce, use, create derivative works of, make, have made, sell, offer for sale, distribute…"
  - §2.4: "NVIDIA claims no ownership rights in outputs. You are responsible for outputs and their subsequent uses."
  - Conditions: follow NVIDIA's Trustworthy AI terms (§2.3). Rights end if you sue claiming the model infringes, or if you
    bypass its guardrails (§2.1). Only redistributing the *weights* needs the licence copy and the "Licensed by NVIDIA Corporation
    under the NVIDIA Open Model License" notice. Shipping generated animations doesn't trigger that.
  - Model card: "This model is ready for commercial use." Use cases listed include "Animations for game and media
    development". Training data: "Proprietary Bones Rigplay Dataset", 700 h of optical mocap, which the README calls
    "commercially-friendly". The card answers "Is there provenance for all datasets used in training? Yes".
    That's a clear contrast with UniMate (CC BY-NC weights, plus Truebones/Mixamo/Objaverse data of mixed or unclear provenance).
- **Kimodo code: Apache-2.0.** SOMA-X body model code (NVlabs/SOMA-X): Apache-2.0.
- **Text encoder: Meta Llama 3 Community License.** Commercial use is allowed below 700M monthly active users. "Built with
  Meta Llama 3" attribution only applies if you distribute Llama materials or a product/service *that uses them*. A game
  that ships pre-made animations doesn't run Llama. If we self-host Kimodo, CEC accepts this licence through the HF gate.
- Kimodo-SMPLX-RP-v1 is the one variant that is **not** commercial (NVIDIA R&D licence). Avoid it. We used SOMA.
- Verdict: **Kimodo-SOMA output is commercial-safe.** This is my reading of the licences, not legal advice.

## Skeleton check
The output is the **77-joint SOMA skeleton (`somaskel77`)**, confirmed. Every NPZ is `posed_joints [T,77,3]`,
`global_rot_mats [T,77,3,3]`, `local_rot_mats`, `root_positions [T,3]`, `foot_contacts [T,6]`, at 30 fps, Y-up, metres,
facing +Z. Internally the model predicts the 30-joint SOMA body, and the fingers are a fixed relaxed pose added on output.
The rest pose is a T-pose with identity global rotations. I recovered it from the NPZ itself (bone offsets are constant to 1e-7), so no torch was needed.

## Retarget (`scripts/retarget_kimodo.py`)
This is a copy of `unimate-plan/scripts/retarget_unimate.py` with the same settings (world-space rotation delta,
leg-length root scaling, ground snap, 2-bone leg IK foot lock, 13° upper-arm abduction floor, 0.85 arm-swing scale, head
roll damping, coat-skirt re-weighting, 30→24 fps), so the UniMate comparison is like-for-like.
Joint map, target ← SOMA77:
| Watcher | SOMA77 | | Watcher | SOMA77 |
|---|---|---|---|---|
| pelvis | Hips | | clavicle_l/r | Left/RightShoulder |
| spine_01 | Spine1 | | upperarm_l/r | Left/RightArm |
| spine_02 | Spine2 | | lowerarm_l/r | Left/RightForeArm |
| spine_03 | Chest | | hand_l/r | Left/RightHand (aimed at HandMiddle1) |
| neck_01 | Neck2 (global rotation, so it includes Neck1) | | thigh_l/r | Left/RightLeg |
| head | Head (aimed at HeadEnd) | | calf_l/r | Left/RightShin |
| fingers | not mapped (Watcher keeps the build's curl) | | foot_l/r, ball_l/r | Left/RightFoot, Left/RightToeBase |
Unused: Neck1 (folded into Neck2), HeadEnd, Jaw, Eyes, finger chains, ToeEnd.
One improvement over the UniMate run: foot locking uses **Kimodo's own foot-contact labels** (UniMate had none).

Retargeting issues found:
- Watcher legs are 1.10× SOMA's, so root travel is scaled 1.10 (walk 5.7 m in 6 s; jog 7.1 m).
- The old "planted lowest-sole" slide metric reads 22 mm/frame on the walk because the prompt asked for *dragging* steps,
  so swing feet stay under 1 cm. On the frames Kimodo labels as contact, heel/toe slide is **0.1–1.8 mm/frame**
  on every clip (`retarget/retarget_report.json`). The deepest sole dip is 8.5 mm (jog). Both are fine.
- Hands-in-pockets: the coat has no pocket openings, so the hands rest on, and slightly into, the coat at the hips. It needs
  a pocket-pose fix or a hand-hide/cloth tweak for close shots.
- The 13° arm-abduction floor (kept to protect the coat) slightly opens arms that Kimodo holds tight to the body.
- Wide stances (sidestep in the chain) splay the skinned coat. It's not simulated cloth.
- The BVH files the demo downloads use SOMA's internal joint axes (bones along +X), not the standard T-pose. Use the NPZ
  (as here) or the demo's "Standard T-pose" BVH option if anyone imports BVH directly.

## Quality verdict vs UniMate (same retarget, camera and Workbench preview)
UniMate references: v2 mixamo slot reps 0–2 (2 s each); pier walk from session 1.
| Motion | Kimodo | UniMate | Verdict |
|---|---|---|---|
| Weary pier walk (6 s) | Natural, steady, heavy walk, head about 23° down, small arm swing, clean foot plants | Crouched, bent-over gait with arms clawed forward in all 3 reps | **Kimodo, by a lot** |
| Startled flinch (4 s) | Hands come up to shield the face and hold, then lower. Reads as "shield face" more than a sudden jolt (no big body recoil) | Wild poses: wide crouch, arms flung, one rep throws arms overhead | **Kimodo** (usable but tame) |
| Hands into pockets (4 s) | Hands travel to the front hip pockets and stay, relaxed stance | Hands hover at chest/belly, never reach pockets, slight hunch | **Kimodo** (needs a coat-pocket fix) |
| Wary look left/right (6 s) | Head turns up to 55° each way, body still and upright, subtle and believable | Leaning, one arm stuck out; only rep 2 turns the head | **Kimodo** |
| Stiff jog → stop (6 s) | Clear jog with stiff, elbows-out arms, slows and stops (end speed 0.08 m/s) | Folds over at the waist, head down to the knees in 2 reps, then stands | **Kimodo, by a lot** |
| Sidestep dodge → walk (6 s) | Walks, dips and sidesteps about 0.2 m (hips drop 20 cm), recovers, **but stops** instead of walking on | Hunched stumbles; the dodge isn't readable | **Kimodo** (partial prompt adherence) |
| Chained sequence (10 s, 5×2 s) v1 | Jog→stop ✔, hands to hips ✔, look left/right ✔ (88° head turn), **flinch missing**, sidestep+walk ✔ but turns about 70° | Jog and stop OK, then crouches and collapses mid-chain | **Kimodo** |
| Chained sequence v2 (reworded) | Jog→stop ✔, pockets weak (hands stay chest-high), **big startle with arms up ✔**, big jump-sidestep ✔, walks on ✔ but keeps arms half raised | (same UniMate chain) | **Kimodo**. Pick v1 or v2 per beat |
Overall: Kimodo is far more natural and grounded on every motion, with no broken poses or collapses. It follows prompts
partly when a prompt asks for timing ("then", "continue walking") or packs several actions into 2 s. Kimodo's minimum
prompt length is 2 s and its maximum clip is 10 s, so long beats need fewer, longer segments or stitching. It's the
commercial-safe UniMate replacement. UniMate can stay for drafts only.

## Files (all under `kimodo-test/`)
- Best previews: `comparison/sbs_<motion>.mp4` (Kimodo | UniMate rep 0 | rep 1 | rep 2) and `previews/clips/<motion>.mp4`
- Contact sheets: `previews/contact_sheet_single_kimodo.png`, `previews/contact_sheet_chained_kimodo.png` (v1 top, v2 bottom),
  `previews/per_prompt/sheet_<motion>_kimodo.png`, `comparison/compare_sheet_<motion>.png` (row 1 Kimodo, rows 2–4 UniMate)
- Watcher exports: `exports/glb/watcher_kimodo_<motion>.glb` (full character, textures, one clip, 24 fps, root motion on pelvis)
  and `exports/fbx/watcher_kimodo_<motion>_anim.fbx` (rig + clip only, to import onto the existing Watcher skeleton)
- `retarget/watcher_kimodo.blend` (all 8 actions `Watcher_Kimodo_*`), `retarget/retarget_report.json`, `retarget/measure.json`
- Raw Kimodo output: `raw/<motion>.npz`, `.bvh`, `.log.json`, `raw/<motion>_shots/generated.png` (demo screenshot)
- `scripts/` (retarget, preview, measure, export, sheets, compare), `prep/space/drive.py` (demo driver), `licenses/`
- Tools added: `/workspace/tools/kimodo` (repo clone, 122 MB), `/workspace/tools/pw-venv` (Playwright + Pillow, 244 MB)

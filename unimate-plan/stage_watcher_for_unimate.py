"""Stage the preprocessed Watcher rig as a UniMate inference "dataset" + config.
Plain python3 + numpy. Writes ONLY under unimate-plan/work/. Downloads nothing. UNTESTED against the
model, because the checkpoint has not been downloaded.

Inputs  : work/preprocess_out/{cond.npy, motions/*.npz}  (from run_preprocess_char.sh / preprocess_char.py)
          path to the downloaded HF run dir, e.g. /workspace/tools/unimate/outputs/unimate_uniml3d_f60_v2
Outputs : work/features_watcher/{cond.npy, motions/, captions.json}
          work/exp_watcher/{config.json, dataset_stats.npy, checkpoints -> <hf run>/checkpoints}
          work/test_cases_watcher.json, work/expand_cases_watcher.json
Usage   : python3 stage_watcher_for_unimate.py <hf_run_dir> [--slot mixamo|objaverse] [--device cuda|cpu]

Why a "slot": the sampler only knows object types inside config.dataset.dataset_list. The stats are
per dataset type, so --slot mixamo (default) normalises the Watcher with Mixamo-humanoid stats.
--slot objaverse uses Objaverse stats instead. Try both and compare.
"""
import json, os, shutil, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
W = os.path.join(HERE, 'work')
args = sys.argv[1:]
hf_run = args[0]
slot = args[args.index('--slot') + 1] if '--slot' in args else 'mixamo'
device = args[args.index('--device') + 1] if '--device' in args else 'cuda'

pre = os.path.join(W, 'preprocess_out')
feat = os.path.join(W, 'features_watcher')
os.makedirs(os.path.join(feat, 'motions'), exist_ok=True)
cond = np.load(os.path.join(pre, 'cond.npy'), allow_pickle=True).item()
assert list(cond) == ['Watcher'], cond.keys()       # object_type must not contain '-' (test-case keys split on it)
caps = {
    'Watcher-Watcher_Walk-000': 'An object walks forward slowly and heavily with small arm swings.',
    'Watcher-Watcher_WalkCycle_InPlace-000': 'An object walks slowly in place.',
}
cond['Watcher']['captions'] = caps
np.save(os.path.join(feat, 'cond.npy'), cond, allow_pickle=True)
for f in os.listdir(os.path.join(pre, 'motions')):
    shutil.copy2(os.path.join(pre, 'motions', f), os.path.join(feat, 'motions', f))
json.dump(caps, open(os.path.join(feat, 'captions.json'), 'w'), indent=1)

exp = os.path.join(W, 'exp_watcher')
os.makedirs(exp, exist_ok=True)
cfg = json.load(open(os.path.join(hf_run, 'config.json')))
cfg['dataset']['dataset_list'] = [slot]
cfg[slot]['path'] = feat
cfg['sampling']['device'] = device
cfg['experiment']['output_dir'] = exp
json.dump(cfg, open(os.path.join(exp, 'config.json'), 'w'), indent=4)
shutil.copy2(os.path.join(hf_run, 'dataset_stats.npy'), os.path.join(exp, 'dataset_stats.npy'))
ck = os.path.join(exp, 'checkpoints')
if not os.path.exists(ck) and os.path.isdir(os.path.join(hf_run, 'checkpoints')):
    os.symlink(os.path.join(hf_run, 'checkpoints'), ck)

prompts = json.load(open(os.path.join(HERE, 'watcher_prompts.json')))
json.dump(prompts['single'], open(os.path.join(W, 'test_cases_watcher.json'), 'w'), indent=1)
json.dump(prompts['expand'], open(os.path.join(W, 'expand_cases_watcher.json'), 'w'), indent=1)
print('staged:', feat, exp, 'slot=', slot, 'device=', device)

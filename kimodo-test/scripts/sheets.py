"""Contact sheets in the unimate-plan style (180x240 tiles).
 1) previews/contact_sheet_single_kimodo.png : 6 evenly spaced frames per single-prompt clip, one row per clip
 2) previews/contact_sheet_chained_kimodo.png: every 24th frame of the chained sequence
 3) comparison/compare_sheet_<name>.png       : row 1 Kimodo, rows 2-4 UniMate rep_0..2 (6 evenly spaced frames each)
 4) previews/per_prompt/sheet_<name>_kimodo.png
Run with a python that has Pillow; needs ffmpeg."""
import os, glob, subprocess, tempfile
from PIL import Image
K = '/workspace/watcher-grey-harbour/kimodo-test'
U1 = '/workspace/watcher-grey-harbour/unimate-plan/results/previews/mixamo'
U2 = '/workspace/watcher-grey-harbour/unimate-plan/results_v2/previews/mixamo'
TW, TH = 180, 240
def nframes(mp4):
    r = subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                        'stream=nb_read_frames', '-of', 'csv=p=0', mp4], capture_output=True, text=True)
    return int(r.stdout.strip())
def frames(mp4, idxs):
    out = []
    with tempfile.TemporaryDirectory() as t:
        sel = '+'.join(f'eq(n\\,{i})' for i in idxs)
        subprocess.run(['ffmpeg', '-v', 'error', '-i', mp4, '-vf', f"select='{sel}',scale={TW}:{TH}", '-vsync', '0',
                        os.path.join(t, 'f%03d.png')], check=True)
        for f in sorted(glob.glob(os.path.join(t, '*.png'))): out.append(Image.open(f).convert('RGB').copy())
    return out
six = lambda n: [round(i * (n - 1) / 5) for i in range(6)]
def sheet(rows, path):
    cols = max(len(r) for r in rows)
    im = Image.new('RGB', (cols * TW, len(rows) * TH), (40, 40, 40))
    for y, r in enumerate(rows):
        for x, fr in enumerate(r): im.paste(fr, (x * TW, y * TH))
    os.makedirs(os.path.dirname(path), exist_ok=True); im.save(path); print('wrote', path, im.size)
order = ['pier_weary_walk', 'startled_flinch', 'hands_in_pockets', 'wary_look', 'stiff_jog_stop', 'sidestep_dodge']
um = {'pier_weary_walk': (U1, 'Watcher-pierwalk'), 'startled_flinch': (U2, 'Watcher-flinch'), 'hands_in_pockets': (U2, 'Watcher-pockets'),
      'wary_look': (U2, 'Watcher-lookleftright'), 'stiff_jog_stop': (U2, 'Watcher-jogstop'), 'sidestep_dodge': (U2, 'Watcher-sidestep'),
      'chained_sequence': (U2, 'Watcher-startleseq'), 'chained_sequence_v2': (U2, 'Watcher-startleseq')}
clip = lambda n: f'{K}/previews/clips/{n}.mp4'
rows = []
for n in order:
    r = frames(clip(n), six(nframes(clip(n)))); rows.append(r); sheet([r], f'{K}/previews/per_prompt/sheet_{n}_kimodo.png')
sheet(rows, f'{K}/previews/contact_sheet_single_kimodo.png')
sheet([frames(clip(c), list(range(0, nframes(clip(c)), 24))) for c in ('chained_sequence', 'chained_sequence_v2')], f'{K}/previews/contact_sheet_chained_kimodo.png')
for n in order + ['chained_sequence', 'chained_sequence_v2']:
    d, p = um[n]
    us = sorted(glob.glob(f'{d}/{p}-rep_*.mp4'))
    if n.startswith('chained_sequence'):
        kr = frames(clip(n), list(range(0, nframes(clip(n)), 24)))
        urs = [frames(u, list(range(0, nframes(u), 24))) for u in us]
    else:
        kr = frames(clip(n), six(nframes(clip(n)))); urs = [frames(u, six(nframes(u))) for u in us]
    sheet([kr] + urs, f'{K}/comparison/compare_sheet_{n}.png')

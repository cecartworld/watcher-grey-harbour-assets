"""Contact sheets for results_v2 Workbench previews (same layout as session 1: 180x240 tiles;
singles = 6 evenly spaced frames per clip, one row per clip; sequence = every 24th frame, one row per rep).
Usage: python3 contact_sheets_v2.py <previews_dir> <slot>"""
import sys, os, glob, subprocess, tempfile
from PIL import Image
D, SLOT = sys.argv[1], sys.argv[2]
TW, TH = 180, 240
def frames(mp4, idxs):
    out = []
    with tempfile.TemporaryDirectory() as t:
        sel = '+'.join(f'eq(n\\,{i})' for i in idxs)
        subprocess.run(['ffmpeg', '-v', 'error', '-i', mp4, '-vf', f"select='{sel}',scale={TW}:{TH}", '-vsync', '0',
                        os.path.join(t, 'f%03d.png')], check=True)
        for f in sorted(glob.glob(os.path.join(t, '*.png'))):
            out.append(Image.open(f).convert('RGB').copy())
    return out
def nframes(mp4):
    r = subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                        'stream=nb_read_frames', '-of', 'csv=p=0', mp4], capture_output=True, text=True)
    return int(r.stdout.strip())
def sheet(clips, idx_fn, name):
    rows = [frames(c, idx_fn(nframes(c))) for c in clips]
    cols = max(len(r) for r in rows)
    im = Image.new('RGB', (cols * TW, len(rows) * TH), (40, 40, 40))
    for y, r in enumerate(rows):
        for x, fr in enumerate(r): im.paste(fr, (x * TW, y * TH))
    p = os.path.join(D, name); im.save(p); print('wrote', p, im.size, len(rows), 'rows')
allc = sorted(glob.glob(os.path.join(D, SLOT, '*.mp4')))
singles = [c for c in allc if 'startleseq' not in c]
seq = [c for c in allc if 'startleseq' in c]
sheet(singles, lambda n: [round(i * (n - 1) / 5) for i in range(6)], f'contact_sheet_single_{SLOT}.png')
sheet(seq, lambda n: list(range(0, n, 24)), f'contact_sheet_startleseq_{SLOT}.png')

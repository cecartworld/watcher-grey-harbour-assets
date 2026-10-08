"""Contact sheets for pockets-v2 (same 180x240 tile style as kimodo-test/scripts/sheets.py), Pillow + ffmpeg.
 previews/contact_sheet_pockets_v2.png      : 6 evenly spaced frames per clip (full-body previews), one row per clip
 previews/contact_sheet_insertion_closeup.png: pockets_J hip close-ups through the insertion (wearer's left row, right row)
 previews/contact_sheet_walk_closeup.png    : walk_pockets_A hip close-up, every 12th frame"""
import os, glob, subprocess, tempfile
from PIL import Image, ImageDraw, ImageFont
P = '/workspace/watcher-grey-harbour/kimodo-test/pockets-v2'
FONT = '/usr/share/fonts/truetype/sand-box/google/Inter/Inter-VariableFont_opsz,wght.ttf'
def nframes(mp4):
    r = subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                        'stream=nb_read_frames', '-of', 'csv=p=0', mp4], capture_output=True, text=True)
    return int(r.stdout.strip())
def frames(mp4, idxs, tw, th):
    out = []
    with tempfile.TemporaryDirectory() as t:
        sel = '+'.join(f'eq(n\\,{i})' for i in idxs)
        subprocess.run(['ffmpeg', '-v', 'error', '-i', mp4, '-vf', f"select='{sel}',scale={tw}:{th}", '-vsync', '0',
                        os.path.join(t, 'f%03d.png')], check=True)
        for f in sorted(glob.glob(os.path.join(t, '*.png'))): out.append(Image.open(f).convert('RGB').copy())
    return out
def sheet(rows, labels, path, tw, th, frame_labels=None):
    cols = max(len(r) for r in rows); LW = 215
    im = Image.new('RGB', (LW + cols * tw, len(rows) * th), (40, 40, 40)); d = ImageDraw.Draw(im)
    try: font = ImageFont.truetype(FONT, 14); small = ImageFont.truetype(FONT, 12)
    except Exception: font = small = ImageFont.load_default()
    for y, (r, lab) in enumerate(zip(rows, labels)):
        d.multiline_text((8, y * th + 10), lab, fill=(235, 235, 235), font=font, spacing=4)
        for x, fr in enumerate(r):
            im.paste(fr, (LW + x * tw, y * th))
            if frame_labels: d.text((LW + x * tw + 6, y * th + th - 18), frame_labels[y][x], fill=(255, 255, 160), font=small)
    im.save(path); print('wrote', path, im.size)
six = lambda n: [round(i * (n - 1) / 5) for i in range(6)]
clips = [('pockets_J', 'pockets_J (best)\n"a person slowly puts\nboth hands deep in their\npockets and slouches."'),
         ('pockets_G', 'pockets_G\n"a person puts both\nhands in their pockets."'),
         ('pockets_F', 'pockets_F (3-seg chain)\nstand / put hands in\ncoat pockets / hold'),
         ('pockets_A', 'pockets_A (your phrasing)\n"A man slowly slides both\nhands deep into his coat\npockets and slouches."'),
         ('walk_pockets_A', 'walk_pockets_A (best walk)\n"A person walks forward\nslowly with both hands in\nthe pockets, shoulders\nslumped, leaning\nslightly forward."')]
rows, labs, fl = [], [], []
for c, lab in clips:
    mp4 = f'{P}/previews/clips/{c}_full.mp4'; idx = six(nframes(mp4))
    rows.append(frames(mp4, idx, 180, 240)); labs.append(lab); fl.append(['f%d' % (i + 1) for i in idx])
sheet(rows, labs, f'{P}/previews/contact_sheet_pockets_v2.png', 180, 240, fl)
# insertion close-ups (pockets_J: both hands fully in by ~f76; ramp starts ~f45)
idx = list(range(41, 100, 9))
rows = [frames(f'{P}/previews/clips/pockets_J_close.mp4', idx, 260, 260), frames(f'{P}/previews/clips/pockets_J_closeR.mp4', idx, 260, 260)]
sheet(rows, ['pockets_J\nwearer\'s LEFT\nhip close-up', 'pockets_J\nwearer\'s RIGHT\nhip close-up'], f'{P}/previews/contact_sheet_insertion_closeup.png', 260, 260,
      [['f%d' % (i + 1) for i in idx]] * 2)
mp4 = f'{P}/previews/clips/walk_pockets_A_close.mp4'; idx = list(range(0, nframes(mp4), 12))
sheet([frames(mp4, idx, 200, 200)], ['walk_pockets_A\nwearer\'s LEFT\nhip close-up'], f'{P}/previews/contact_sheet_walk_closeup.png', 200, 200, [['f%d' % (i + 1) for i in idx]])

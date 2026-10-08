I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; W=$I/work/run_when_free.sh; cd $I
for f in Hook:Laugh:12 OldJory:Drink:48 Silas:Cards:30 Ned:Talk:20 Barnaby:Toast:30 DozyDan:Snore:20 Peg:Wipe:20; do
 n=${f%%:*}; rest=${f#*:}; $W $B -b -t 2 glb/chars/INT_TAVERN_Patron_$n.blend -P scripts/wb_shot.py -- $I/work/chk/c_$n.png 1.1 1.1 1.7 0 0.8 0 2.0 500 600 $rest 2>&1 | grep -E "Error" ; done
for f in Brisket:Toast:30 Saveloy:Laugh:12 Chuckles:Talk:20 Gristle:Drink:48 Mortadella:Greet:20; do
 n=${f%%:*}; rest=${f#*:}; $W $B -b -t 2 glb/chars/EVENT_MeatClown_Attendee_$n.blend -P scripts/wb_shot.py -- $I/work/chk/c_$n.png 1.1 1.1 1.7 0 0.8 0 2.0 500 600 $rest 2>&1 | grep -E "Error" ; done
python3 - <<'P'
from PIL import Image, ImageDraw, ImageFont
N=['Hook','OldJory','Silas','Ned','Barnaby','DozyDan','Peg','Brisket','Saveloy','Chuckles','Gristle','Mortadella']
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',22)
S=Image.new('RGB',(500*6,600*2))
for i,n in enumerate(N):
    im=Image.open('work/chk/c_%s.png'%n); d=ImageDraw.Draw(im); d.text((10,8),n,font=F,fill=(255,255,255)); S.paste(im,((i%6)*500,(i//6)*600))
S.save('work/chk/chars_sheet.png'); S.resize((1500,600)).save('work/chk/chars_sheet_small.png')
P

import glob, os, json
import numpy as np, soundfile as sf
S="/workspace/watcher-grey-harbour/voice-catalogue/groups/A-ebb-and-flow-reference/audio"; V="/workspace/watcher-grey-harbour/voice-catalogue/group-A-ebb-and-flow-CLEAN/cleaned"
r={}
for f in sorted(glob.glob(S+"/*.wav")):
    b=os.path.basename(f)[:-4]; o,_=sf.read(f,dtype="float32"); v,_=sf.read(f"{V}/{b}.wav",dtype="float32")
    n=min(len(o),len(v)); o,v=o[:n],v[:n]; g=(o@v)/(v@v+1e-9); res=o-g*v
    r[b]=dict(bg_db=float(10*np.log10((res**2).sum()/((g*v)**2).sum()+1e-12)), clip=int((np.abs(o)>0.985).sum()), peak=float(np.abs(o).max()))
json.dump(r,open("_work/bgratio.json","w"),indent=0)
s=sorted(r.items(),key=lambda kv:-kv[1]["bg_db"])
print("most background:", [(k,round(v["bg_db"],1)) for k,v in s[:8]])
print("median:", [(k,round(v["bg_db"],1)) for k,v in s[160:163]])
print("clipped samples>0 in", sum(1 for v in r.values() if v["clip"]>0), "clips; peaks max", max(v["peak"] for v in r.values()))

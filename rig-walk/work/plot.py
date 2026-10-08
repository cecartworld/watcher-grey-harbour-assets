import json, numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
d=json.load(open('/workspace/watcher-grey-harbour/rig-walk/work/dump.json'))
fig,axs=plt.subplots(len(d),8,figsize=(24,3.6*len(d)))
for r,(name,frs) in enumerate(d.items()):
    idx=np.linspace(0,len(frs)-1,8).astype(int)
    for c,i in enumerate(idx):
        ax=axs[r][c]; f=frs[i]
        hips=np.array(f['Hips'][0])
        # side view: project onto plane perpendicular to direction of travel
        p0=np.array(frs[0]['Hips'][0]); p1=np.array(frs[-1]['Hips'][0]); dv=(p1-p0); dv[2]=0; dv/=np.linalg.norm(dv)
        for bn,(h,t) in f.items():
            h=np.array(h)-hips; t=np.array(t)-hips
            col='r' if 'Left' in bn or bn.startswith('L') else ('b' if 'Right' in bn or bn.startswith('R') else 'k')
            ax.plot([h@dv,t@dv],[h[2],t[2]],col,lw=2)
        ax.set_xlim(-12,12); ax.set_ylim(-17,13); ax.set_aspect('equal'); ax.set_title(f'{name} #{i}',fontsize=8); ax.axis('off')
plt.tight_layout(); plt.savefig('/workspace/watcher-grey-harbour/rig-walk/work/bvh_compare.png',dpi=60)

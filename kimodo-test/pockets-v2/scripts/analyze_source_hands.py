"""Print each Kimodo NPZ: root travel and the hands' hips-relative settled position / distance timeline (SOMA77: LeftHand=14, RightHand=42)."""
import numpy as np, sys, glob
SOMA_IDX = {'Hips':0,'LeftHand':14}
for f in sorted(glob.glob('raw/*.npz')):
    d=np.load(f); P=d['posed_joints']; G=d['global_rot_mats']
    T=P.shape[0]
    # right hand index: after left hand chain: 15 + 19 fingers
    li=14; ri=14+1+19+3  # Left: 11 shoulder,12 arm,13 forearm,14 hand, 15..33 fingers(19); right shoulder 34, arm 35, forearm 36, hand 37
    ri=42
    out=[]
    for side,hi in (('L',li),('R',ri)):
        rel=np.einsum('fji,fj->fi',G[:,0],P[:,hi]-P[:,0])
        fin=np.median(rel[int(T*0.7):],0)
        dist=np.linalg.norm(rel-fin,axis=1)
        out.append((side,fin,dist,rel))
    travel=np.linalg.norm((P[-1,0]-P[0,0])[[0,2]])
    print(f, T, "travel %.2f"%travel)
    for side,fin,dist,rel in out:
        print(" ",side,"final rel (x,y,z)",np.round(fin,3)," dist every 15f:",np.round(dist[::15],2))

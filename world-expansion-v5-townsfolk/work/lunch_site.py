import json, math, sys
sys.argv=['x']; src=open('scripts/find_bureau_site.py').read().split('cands = []')[0]; exec(src)
C=(46.8,-32.6); Y=math.radians(-123.06)
def W(lx,ly): return (C[0]+math.cos(Y)*lx-math.sin(Y)*ly, C[1]+math.sin(Y)*lx+math.cos(Y)*ly)
print('front dir world', [round(v,2) for v in (W(0,-1)[0]-C[0], W(0,-1)[1]-C[1])])
for lx,ly in [(0,-1.0),(-0.5,-1.0),(0.5,-1.0),(-0.6,-1.2),(0.6,-1.2),(-0.8,-0.9),(0.8,-0.9),(-0.9,-0.6),(0.9,-0.6),(-1.0,-1.0),(1.0,-1.0)]:
    x,y=W(lx,ly); hh,who=h(x,y)
    print((lx,ly),'world',(round(x,2),round(y,2)),'route_d',round(route_d(x,y),2),'meet_d',round(min(math.hypot(x-a,y-b) for a,b in MEET),2),'booth',round(math.hypot(x-BOOTH[0],y-BOOTH[1]),2),'res',res_d(x,y,0),'box',round(box_d(x,y),2),'h',hh,who)

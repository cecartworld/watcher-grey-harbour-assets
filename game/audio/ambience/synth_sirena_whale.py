import numpy as np, scipy.signal as ss, scipy.io.wavfile as wf
sr=44100; rng=np.random.default_rng(7)
def bp(x,lo,hi,o=2): return ss.sosfilt(ss.butter(o,[lo,hi],'band',fs=sr,output='sos'),x)
def lp(x,f): return ss.sosfilt(ss.butter(2,f,'low',fs=sr,output='sos'),x)
def hp(x,f): return ss.sosfilt(ss.butter(2,f,'high',fs=sr,output='sos'),x)
def reverb(x,t60=3.5,mix=.55):
    n=int(sr*t60); ir=rng.standard_normal(n)*np.exp(-6.9*np.arange(n)/n); ir=lp(ir,3500)
    w=ss.fftconvolve(x,ir)[:len(x)]; w/=np.max(abs(w))+1e-9; return (1-mix)*x/np.max(abs(x))+mix*w
L=32.0; N=int(sr*L); t=np.arange(N)/sr
# --- siren vocalise: glottal-ish source + "ooh/aah" formants, slow modal melody (D dorian, eerie)
notes=[(62,3),(65,3),(69,4),(67,2),(65,2),(64,4),(62,2),(60,2),(62,6),(0,4)]
f0=np.zeros(N); amp=np.zeros(N); i=0
for m,d in notes:
    k=int(d*sr); f=440*2**((m-69)/12) if m else 0
    f0[i:i+k]=f if f else (f0[i-1] if i else 293); amp[i:i+k]=1 if m else 0; i+=k
f0=ss.savgol_filter(f0,int(sr*.25)|1,2)          # portamento glides
amp=lp(lp(amp,1.5),1.5)
vib=1+0.012*np.sin(2*np.pi*5.2*t)*np.clip(t%4/1.5,0,1)
ph=2*np.pi*np.cumsum(f0*vib)/sr
src=sum(np.sin(h*ph)/h**1.3 for h in range(1,24))+0.03*rng.standard_normal(N)
morph=0.5+0.5*np.sin(2*np.pi*t/11)              # ooh <-> aah
voc=0
for (f1a,f1b,g) in [(320,750,1),(800,1150,.6),(2600,2800,.25),(3300,3400,.12)]:
    voc+= g*(bp(src,f1a*.85,f1a*1.15)*(1-morph)+bp(src,f1b*.85,f1b*1.15)*morph)
voc*=amp; voc+=0.25*np.roll(voc,int(.013*sr))*0  # placeholder
# second voice a fifth below, softer (choral siren shimmer)
voc2=np.roll(voc,int(sr*.04))
voice=lp(hp(voc+0.0*voc2,180),5000)
# --- synthetic seabirds: gull "kee-ow" and tern "kirr" calls
def gull(d=.55):
    n=int(d*sr); tt=np.arange(n)/sr; f=2600-1500*(tt/d)**.7+300*np.sin(np.pi*tt/d)
    s=np.sign(np.sin(2*np.pi*np.cumsum(f)/sr))*.5+np.sin(2*np.pi*np.cumsum(2*f)/sr)*.3
    s=bp(s+0.3*rng.standard_normal(n),900,4500); return s*np.sin(np.pi*tt/d)**.6*(1+.5*np.sin(2*np.pi*35*tt))
def tern(d=.22):
    n=int(d*sr); tt=np.arange(n)/sr; f=3800-900*tt/d
    s=np.sin(2*np.pi*np.cumsum(f)/sr)*(0.5+0.5*np.sign(np.sin(2*np.pi*48*tt)))
    return bp(s,2500,6000)*np.sin(np.pi*tt/d)
birds=np.zeros(N)
for _ in range(9):
    c=gull(rng.uniform(.4,.7)) if rng.random()<.6 else tern()
    p=int(rng.uniform(0,L-1)*sr); birds[p:p+len(c)]+=c[:N-p]*rng.uniform(.25,.6)
# --- mix with distance: voice wetter, high cut, birds sparser
mix=reverb(voice,4.0,.6)*0.9+reverb(birds,2.2,.5)*0.18
mix=lp(mix,4200); mix=hp(mix,150)
# seamless loop: crossfade tail(2s) into head
X=int(2*sr); w=np.linspace(0,1,X); out=mix[:N-X].copy(); out[:X]=out[:X]*w+mix[N-X:]*(1-w)
out=out/np.max(abs(out))*10**(-6/20)
wf.write('sirena.wav',sr,np.stack([out,np.roll(out,int(.011*sr))],1).astype(np.float32))
# --- whales: humpback-ish moan one-shots + spout blow
def moan(d,fa,fb):
    n=int(d*sr); tt=np.arange(n)/sr; f=fa+(fb-fa)*np.sin(np.pi*tt/d/2)**2
    s=sum(np.sin(h*2*np.pi*np.cumsum(f)/sr)/h**2 for h in range(1,8))*(1+.3*np.sin(2*np.pi*7*tt))
    s=bp(s,60,1800)*np.sin(np.pi*tt/d)**1.5; return s
def spout(d=2.2):
    n=int(d*sr); tt=np.arange(n)/sr; s=bp(rng.standard_normal(n),250,3000)
    env=np.minimum(tt/.08,1)*np.exp(-tt*1.8); return s*env+ lp(rng.standard_normal(n),400)*env*.5
for name,sig,tail in [('whale_call_01',moan(3.5,180,420),5),('whale_call_02',np.concatenate([moan(2.0,300,140),np.zeros(sr//3),moan(2.8,150,520)]),5),('whale_spout_01',spout(),3)]:
    x=np.concatenate([sig,np.zeros(int(tail*sr))]); x=lp(reverb(x,4.5,.7),2500)
    x=x/np.max(abs(x))*10**(-3/20); x[-int(.3*sr):]*=np.linspace(1,0,int(.3*sr))
    wf.write(name+'.wav',sr,x.astype(np.float32))

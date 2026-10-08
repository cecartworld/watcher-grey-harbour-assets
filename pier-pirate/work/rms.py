import sys, numpy as np, scipy.io.wavfile as w
for f in sys.argv[1:]:
    sr,x = w.read(f); x = x.astype(np.float32)/32768
    n = len(x)//sr
    r = [20*np.log10(np.sqrt(np.mean(x[i*sr:(i+1)*sr]**2))+1e-9) for i in range(n)]
    print(f.split('/')[-1][:28].ljust(28), 'peak %.1f'%(20*np.log10(np.abs(x).max()+1e-9)), ' '.join('%d'%v for v in r[:70]))

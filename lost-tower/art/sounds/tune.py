"""Is every instrument on the right note? Prints how many cents it is off. bash tools/sounds.sh tune"""
from music import *
def pitch(x,m):
    x=x if x.ndim==1 else x.mean(1); x=x[n(.15):n(.15)+65536]*np.hanning(65536)[:len(x[n(.15):n(.15)+65536])]; s=np.abs(np.fft.rfft(x,2**19)); f=np.fft.rfftfreq(2**19,1/SR); f0=note(m); k=(f>f0*.96)&(f<f0*1.04); return 1200*np.log2(f[k][np.argmax(s[k])]/f0)
for m in (38,45,50,57,62,69,74): print(m, 'pluck %+.0f'%pitch(pluck(m),m), 'strings %+.0f'%pitch(strings(m,3,.1,.1),m), 'singers %+.0f'%pitch(singers(m,3,'a',.1,.1),m), 'cello %+.0f'%pitch(cello([(m,4)],.7),m), 'horn %+.0f'%pitch(horn(m,2.5),m))

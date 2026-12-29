"""Synthesises every sound in the game (original, no samples). Run: python tools/gen_audio.py"""
import numpy as np, wave, os
SR=22050; OUT=os.path.join(os.path.dirname(__file__),'..','assets','audio')
def save(n,x,peak=.8):
    x=np.asarray(x); x=x/max(1e-9,np.abs(x).max())*peak
    with wave.open(os.path.join(OUT,n+'.wav'),'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
hz=lambda m:440*2**((m-69)/12)
def pluck(m,d,b=1.0):
    t=np.arange(int(d*SR))/SR; f=hz(m)
    return (np.sin(2*np.pi*f*t)*np.exp(-t*3)+.35*b*np.sin(4*np.pi*f*t)*np.exp(-t*5)+.12*b*np.sin(2*np.pi*f*4.01*t)*np.exp(-t*12))*np.minimum(1,t/.004)
def mix(L,parts,wrap=False):
    o=np.zeros(int(L*SR))
    for at,x,g in parts:
        i=int(at*SR); idx=np.arange(i,i+len(x))
        if wrap: np.add.at(o,idx%len(o),x*g)
        else:
            k=idx<len(o); o[idx[k]]+=x[k]*g
    return o
save('select',mix(.18,[(0,pluck(79,.18),1)]),.45)
save('store',mix(.6,[(0,pluck(72,.4),1),(.07,pluck(76,.4),1),(.14,pluck(81,.45),1)]),.6)
t=np.arange(int(.22*SR))/SR; save('reject',np.sin(2*np.pi*(190-150*t)*t)*np.exp(-t*14)+.5*np.sin(2*np.pi*150*t)*np.exp(-t*18),.45)
save('find',mix(.7,[(0,pluck(76,.5),1),(.09,pluck(83,.6),1)]),.6)
save('reveal',mix(.4,[(0,pluck(88,.3,.4),.6),(.06,pluck(91,.3,.4),.5)]),.25)
save('tap',mix(.08,[(0,pluck(67,.08),1)]),.35)
save('hint',mix(.6,[(0,pluck(84,.4),1),(.1,pluck(79,.4),1)]),.45)
save('complete',mix(2.2,[(i*.11,pluck(m,1.4),1) for i,m in enumerate([60,64,67,72,76,79,84])]+[(.85,pluck(m,1.3),.7) for m in (72,76,79,84)]),.6)
# 64-beat looping lullaby: soft pad, bass and music-box melody
rng=np.random.default_rng(4); B=60/76; ch=[(48,[60,64,67,71]),(45,[60,64,67,69]),(41,[57,60,64,65]),(43,[59,62,65,67]),(52,[59,62,64,67]),(45,[57,60,64,67]),(50,[57,60,62,65]),(43,[59,62,65,67])]
mel=[76,None,79,83, 81,None,79,None, 77,None,76,72, 74,None,None,None, 79,None,83,86, 84,None,81,79, 77,None,81,77, 79,None,74,None]
parts=[]
for r in range(2):
    for i,(b,c) in enumerate(ch):
        at=(r*32+i*4)*B; d=4*B+1.2; tt=np.arange(int(d*SR))/SR; env=np.minimum(1,tt/1.0)*np.minimum(1,(d-tt)/1.2)
        for m in c: parts.append((at,(np.sin(2*np.pi*hz(m-0)*tt)+.4*np.sin(2*np.pi*hz(m)*1.004*tt))*env,.055))
        parts.append((at,pluck(b,3.2,.3),.33)); parts.append((at+2*B,pluck(b+7,2,.3),.18))
        for k in range(8): parts.append((at+k*B/2+rng.uniform(0,.012),pluck(c[[0,2,1,3,2,1,3,2][k]]+(12 if r else 0),1.1,.4),.085))
    for i,m in enumerate(mel):
        if m: parts.append(((r*32+i)*B+rng.uniform(0,.02),pluck(m-(0 if r else 0),2.4),.21))
save('music',mix(64*B,parts,True),.5)

"""Small voiced formant synth. Original arcade calls, no recorded voices."""
from math import pi, exp, sin, tanh, cos
from random import Random
from pathlib import Path
import wave, struct
rng=Random(2430)
sr=22050
# First three formants in Hz, voicing and air
vowels={
 'r':(380,1050,1420,.84,.04),'a':(800,1260,2530,1,.02),'u':(370,820,2210,.95,.015),
 'n':(260,1240,2300,.57,.01),'d':(550,1690,3100,.36,.45),'w':(300,630,2220,.72,.01),
 'o':(500,880,2440,1,.01),'e':(560,1750,2460,.94,.01),'i':(300,2280,3040,.94,.02),
 'f':(900,3150,4300,0,.7),'t':(1080,3710,5200,0,1),'k':(730,1660,2860,0,1),
 'h':(870,1400,2620,.1,.55),'l':(380,1230,2600,.68,.01),'_':(0,0,0,0,0)}
calls={'round1':'r8 a10 u5 n7 d2 _3 w6 a10 n9','round2':'r8 a10 u5 n7 d2 _4 t4 u19',
 'final':'f6 a8 i8 n4 e5 l4 _3 r6 a10 u6 n6 d3','fight':'f8 a15 i11 _3 t4',
 'ko':'k5 e12 i7 _6 o27 u11','laugh':'h5 a10 _2 h5 a12 _3 h5 a19'}
Path("audio").mkdir(exist_ok=True)
for name,call in calls.items():
    values=[]
    phase=0
    for j,part in enumerate(call.split()):
        symbol=part[0]
        count=int(sr*.01*int(part[1:]))
        v=vowels[symbol]
        pitch=(143 if name!='laugh' else 184)+14*sin(j*1.4)
        gain=[1,.62,.26]
        coeff=[2*exp(-pi*b/sr)*cos(2*pi*f/sr) for f,b in zip(v,[90,125,185])]
        damp=[exp(-2*pi*b/sr) for b in [90,125,185]]
        a,b=[0]*3,[0]*3
        for n in range(count):
            t=n/count
            phase=(phase+pitch*(1.15-.27*t)/sr)%1
            raw=(1 if phase<.1 else -.11)*v[3]+rng.uniform(-1,1)*v[4]
            z=0
            for q in range(3):
                wavelet=raw+coeff[q]*a[q]-damp[q]*b[q]
                z+=(wavelet-b[q])*gain[q]
                b[q],a[q]=a[q],wavelet
            values.append(tanh(z*.14)*min(1,n/70,(count-n)/110))
    values += [0.0]*5200
    out=bytearray()
    for n,value in enumerate(values):
        echo=values[n-1980]*.23 if n>1980 else 0
        out+=struct.pack('<h',int(23600*(value+echo)))
    with wave.open('audio/'+name+'.wav','wb') as dest:
        dest.setparams((1,2,sr,0,'NONE',''))
        dest.writeframes(out)

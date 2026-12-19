"""Render the game's original mono sample bank."""
import math, random, wave, struct, os
from pathlib import Path
random.seed(69)
Path("audio").mkdir(exist_ok=True)
rate = 22050
tau = math.tau
for name in ['n'+str(i) for i in range(12)]+['bell','jump','hit','heavy','swish','voice','tap','parry','super','love','kick','snare']:
    length = {'heavy':.32,'super':1.05,'love':1,'bell':.62,'tap':.09,'swish':.16}.get(name,.38)
    samples = bytearray()
    low = 0
    for i in range(int(rate*length)):
        t = i/rate
        u = t/length
        noise = random.uniform(-1,1)
        low = .78*low+.22*noise
        def osc(f):
            return math.sin(tau*f*t)
        if name.startswith('n'):
            f = 220*2**(int(name[1:])/12)
            value = (.41*osc(f)+.18*osc(f*2.006)+.12*osc(f*3.99)+.35*math.tanh(2*osc(f/4)))*math.exp(-4*u)
        elif name in ['heavy','hit','kick','snare']:
            f = {'heavy':47,'hit':104,'kick':54,'snare':185}[name]
            value = math.exp(-6*u)*(.8*math.tanh(2*osc(f+130*math.exp(-28*u)))+noise*(.13 if name=='kick' else .8))
        elif name=='swish':
            value = low*math.sin(u*math.pi)*1.7
        elif name=='voice':
            value = .45*math.tanh(4*osc(128+10*osc(6)))*osc(345)*abs(osc(4))
        elif name in ['love','super']:
            f = [330,415,494,659,830][min(4,int(5*u))]
            value = .42*osc(f)*abs(osc(2.5))+.23*osc(165)+(.45*low if name=='super' else .15*osc(247))
        else:
            f = {'jump':240+550*u,'tap':632,'parry':1270,'bell':880}[name]
            value = (.6*osc(f)+.27*osc(f*1.5)+.12*osc(f*2.03))*math.exp(-4*u)
        samples += struct.pack('<h',int(23500*max(-1,min(1,value))*min(1,i/45,(1-u)*18)))
    with wave.open('audio/'+name+'.wav','wb') as out:
        out.setparams((1,2,rate,0,'NONE',''))
        out.writeframes(samples)

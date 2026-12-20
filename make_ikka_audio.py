"""Original Rasheed Ikka kitchen sound effects (no sampled recordings)."""
from pathlib import Path
import math, random, struct, wave

RATE=22050
rng=random.Random(2308)
for name,seconds in (("ikka_flip",.24),("ikka_sizzle",.40),("ikka_clang",.30),("ikka_griddle",.18)):
    frames=bytearray()
    smooth=0.0
    count=int(RATE*seconds)
    for i in range(count):
        t=i/RATE
        u=t/seconds
        noise=rng.uniform(-1,1)
        smooth=.82*smooth+.18*noise
        if name=="ikka_flip":
            value=.35*math.sin(math.tau*(300*t+220*t*t))*math.exp(-8*u)+.65*smooth*math.sin(math.pi*u)
        elif name=="ikka_sizzle":
            value=.50*(noise-smooth)*math.exp(-3.2*u)*(.55+.45*math.sin(math.tau*41*t)**2)
        elif name=="ikka_clang":
            value=sum(a*math.sin(math.tau*f*t) for a,f in [(.40,840),(.25,1247),(.16,1961)])*math.exp(-7*u)+.13*noise*math.exp(-13*u)
        else:
            value=(.55*math.sin(math.tau*105*t)+.30*math.sin(math.tau*238*t)+.24*noise)*math.exp(-7*u)
        value*=min(1,i/50,(count-i)/85)
        frames.extend(struct.pack("<h",int(24500*max(-1,min(1,value)))))
    with wave.open(str(Path("audio")/(name+".wav")),"wb") as out:
        out.setparams((1,2,RATE,0,"NONE",""))
        out.writeframes(frames)

extends RefCounted
# One call to tick = one simulation frame. The renderer only reads these states.
const LP=0
const THROW=18
const BOLT=19
const RISE=20
const SWEEP=21
const CHARGE=22
const SUPER=23
const COUNTER=24
const BARRAGE=25
const RIZZ=26
const STEP=27
const STANCE=28
const SLAM=29
const RUSH=30
const MIRAGE=31
const BOSS=preload("res://BossData.gd")
# Startup / active / recovery / damage / reach / center height / half-height / guard / poses
# Guard 0 = mid, 1 = low, 2 = overhead, 3 = grab.
const DATA=[
 [4,3,8,38,71,84,17,0,[0,3,0]], [7,4,12,68,81,77,21,0,[2,3,1]],
 [11,5,19,112,83,72,26,0,[2,4,3,1]], [5,4,10,44,66,53,18,0,[1,10,0]],
 [8,5,14,78,86,64,19,0,[10,11,10]], [14,6,22,131,82,99,23,2,[1,10,12,11,10]],
 [4,3,8,33,62,51,15,0,[5,6,5]], [6,4,13,65,72,55,15,0,[5,6,1]],
 [9,6,20,98,65,94,52,0,[5,2,8,1,5]], [5,4,9,37,76,22,13,1,[5,7,5]],
 [8,6,16,68,84,19,14,1,[5,7,10]], [13,6,23,104,96,18,14,1,[10,5,7,5,1]],
 [4,5,9,35,60,56,21,2,[9,3,9]], [6,6,12,61,70,50,24,2,[9,4,9]],
 [9,7,16,89,74,45,29,2,[9,2,4,1,9]], [4,7,8,40,60,39,24,2,[9,10,9]],
 [7,7,13,70,82,42,26,2,[9,13,10]], [10,9,16,102,86,46,31,2,[10,9,13,11,9]],
 [5,3,25,125,46,56,40,3,[1,4,2,16,0]], [12,2,22,80,0,65,14,0,[2,5,14,1,0]],
 [5,12,28,129,61,92,59,0,[5,8,10]], [9,13,21,113,97,22,17,1,[10,5,7,10,1]],
 [7,11,23,122,78,75,23,0,[2,1,3,4,1]], [9,43,32,54,83,70,52,0,[5,2,14,10,0]],
 [3,18,26,149,89,70,40,0,[1,15,0]], [13,19,23,42,0,57,18,0,[5,2,14,4,1]],
 [15,6,26,90,0,70,21,0,[15,1,14,2,0]],
 [14,1,20,0,0,0,0,0,[15,2,1]],
 [23,1,21,0,0,0,0,0,[15,14,19,0]],
 [18,3,30,88,0,20,22,1,[2,8,14,0]],
 [8,15,22,84,76,72,33,0,[1,4,3,4,1]],
 [18,6,26,76,0,61,21,0,[15,2,14,1]]]
const LABELS=["LP","MP","HP","LK","MK","HK"]
var p
var cpu
var shots=[]
var fx=[]
var sounds=[]
var freeze=0
var cinematic=0
var director=0
var clock=5940
var elapsed=0
var difficulty=1
var dummy=0
var training=false
var score=0
var winner=-1
var directions=[]
var history=[]
var charge=0
var release=0
var last_dir=5
var pending=-1
var expire=0
var enhance=false
var thought=0
var plan=0
var ai_low=false
var lag=[]
var chain=0
var stats=[0,0]
var ai_style=0
var stage=23
var form=0
var transform_time=0
var tier=2
const PERSONALITY=[
    [0,0,2,CHARGE],[THROW,CHARGE,RISE,2],[SWEEP,1,BOLT,7],[CHARGE,RISE,4,5],
    [9,SWEEP,BARRAGE,6],[THROW,5,4,RISE],[COUNTER,1,11,4],[COUNTER,THROW,0,SWEEP],
    [RIZZ,7,BARRAGE,1],[RISE,CHARGE,THROW,5]]

func fighter(side,meter):
    return {"side":side,"x":305.0+220*side,"y":0.0,"face":1-2*side,"vx":0.0,"vy":0.0,"walk":0,"low":false,"guard":false,"hp":1000,"meter":meter,"move":-1,"age":0,"touch":false,"stun":0,"block":0,"floor_time":0,"safe":0,"combo":0,"ex":false,"counter":0,"hit":0,"jump_face":1,"stance":0}

# A private shuffle bag keeps deliveries independent of AI random rolls.
const TASKS=["PUNCH","KICK","BLOCK","JUMP HIT","LOW HIT","HEAVY","LIGHT","THROW"]
const PAIRS=[[0,1],[2,1],[3,4],[5,6],[2,0],[7,1],[3,2],[4,5]]
const GIFTS=["PATCH","AURA","SHIELD","ECHO","RETURN"]
const OFFER_TIME=420
var gifts_on=true
var gift_rng=RandomNumberGenerator.new()
var bag=[]
var previous_pair=-1
var offer=[]
var rewards=[]
var gift_wait=0
var gift_time=0
var gift_note=""
var note_time=0
var charm=-1
var deliveries=0

func _init():
    gift_rng.randomize()

func reset_gifts():
    offer.clear()
    rewards.clear()
    gift_wait=gift_rng.randi_range(130,205)
    gift_time=0
    note_time=0
    gift_note=""
    charm=-1
    deliveries=0

func deal():
    if bag.is_empty():
        bag=range(PAIRS.size())
    var index=gift_rng.randi_range(0,bag.size()-1)
    if bag.size()>1 and bag[index]==previous_pair: index=(index+1)%bag.size()
    previous_pair=bag.pop_at(index)
    offer=PAIRS[previous_pair].duplicate()
    var pool=[0,1,2,3,4]
    if p.hp==1000: pool.erase(0)
    if p.meter>=100: pool.erase(1)
    pool.erase(charm)
    rewards.clear()
    for i in 2:
        rewards.append(pool.pop_at(gift_rng.randi_range(0,pool.size()-1)))
    gift_time=OFFER_TIME
    sounds.append("bell")

func gift_tick():
    if training or not gifts_on: return
    if note_time>0: note_time-=1
    if gift_time>0:
        gift_time-=1
        if gift_time==0:
            offer.clear()
            gift_wait=gift_rng.randi_range(150,240)
    else:
        gift_wait-=1
        if gift_wait<=0: deal()

func qualifies(task,id,defending):
    if defending: return task==2
    match task:
        0: return id<18 and id%6<3
        1: return id<18 and id%6>=3
        3: return id>=12 and id<18
        4: return id in [9,10,11,SWEEP]
        5: return id<18 and id%3==2
        6: return id<18 and id%3==0
        7: return id==THROW
    return false

func claim(id,defending):
    for i in offer.size():
        if not qualifies(offer[i],id,defending): continue
        var reward=rewards[i]
        gift_note=GIFTS[reward]
        match reward:
            0:
                var heal=mini(90,1000-p.hp)
                p.hp+=heal
                gift_note="PATCH +"+str(heal)+" HP"
            1:
                var gain=mini(35,100-p.meter)
                p.meter+=gain
                gift_note="AURA +"+str(gain)
            _: charm=reward
        deliveries+=1
        score+=500
        gift_note+=" / +500"
        note_time=90
        gift_time=0
        offer.clear()
        gift_wait=gift_rng.randi_range(190,310)
        sounds.append("tap")
        return

func reset(a=0,b=0):
    reset_gifts()
    tier=2 if stage in [28,30] else stage%3
    form=0
    transform_time=0
    p=fighter(0,a)
    cpu=fighter(1,b)
    shots.clear()
    fx.clear()
    sounds.clear()
    directions.clear()
    lag.clear()
    history.clear()
    charge=0
    release=0
    pending=-1
    last_dir=5
    freeze=0
    cinematic=0
    thought=18
    plan=0
    chain=0
    elapsed=0
    clock=5940
    winner=-1
    stats=[0,0]

func motion(seq):
    if directions.size()<seq.size(): return false
    var i=directions.size()-seq.size()
    if elapsed-directions[i][1]>16+seq.size()*4: return false
    for value in seq:
        if directions[i][0]!=value: return false
        i+=1
    return true

func read_pad(dx,dy,buttons,held):
    var d=5+dx*p.face+3*dy
    if d!=last_dir:
        last_dir=d
        if d!=5:
            if buttons==0:
                history.push_front(str(d))
                if history.size()>7: history.pop_back()
            directions.append([d,elapsed])
            if directions.size()>12: directions.pop_front()
    if dx*p.face<0:
        charge+=1
        if charge>=34: release=12
    else:
        charge=0
        release-=1
    if buttons==0: return
    var key=0
    for i in 6:
        if buttons & (1<<i): key=i
    var cmd=key
    if p.y>0: cmd+=12
    elif held&9==9: cmd=THROW
    elif p.meter>=100 and (motion([2,3,6,2,3,6]) and key<3 or held&7==7): cmd=SUPER
    elif key<3 and release>0 and dx*p.face>0: cmd=CHARGE
    elif key<3 and motion([6,2,3]): cmd=RISE
    elif key<3 and motion([2,3,6]): cmd=BOLT
    elif key>=3 and motion([2,1,4]): cmd=SWEEP
    elif dy<0: cmd+=6
    enhance=cmd in [BOLT,RISE,SWEEP,CHARGE] and p.meter>=40 and (held&7 in [3,5,6,7] or held&56 in [24,40,48,56])
    pending=cmd
    expire=elapsed+8
    if cmd>=BOLT: directions.clear()
    history.push_front(str(d)+" "+LABELS[key])
    if history.size()>7: history.pop_back()

func locked(f):
    return f.stun>0 or f.floor_time>0 or f.block>0

func begin(f,id,boost=false):
    if id<0 or locked(f) or (id==SUPER and f.meter<100): return false
    if id==STANCE and (f.meter<40 or f.stance>0): return false
    if f.move>=0:
        if not f.touch or (f.move>=18 and not (f.move in [RISE,SWEEP,CHARGE,RUSH] and id==SUPER)): return false
        if id<18 and (id%3<=f.move%3 or f.move>=12): return false
        if id==THROW: return false
    if f.y>0 and (id<12 or id>=18): return false
    if f.y==0 and id>=12 and id<18: return false
    f.ex=boost and f.meter>=40
    if f.ex: f.meter-=40
    if id==SUPER:
        f.meter=0
        cinematic=38
        director=f.side
        sounds.append("super")
    else:
        sounds.append("swish")
    if id<SUPER: f.meter=mini(100,f.meter+1)
    f.guard=false
    f.low=(id>=6 and id<12) or id==SWEEP
    f.walk=0
    f.move=id
    f.touch=false
    f.age=0
    if id==RISE: f.safe=8
    if id in [CHARGE,SWEEP] and f.ex: f.safe=12
    return true

func steer(f,dx,dy,jump):
    f.walk=0
    if f.move>=0 or locked(f) or f.y>0: return
    f.low=dy<0
    f.guard=dx*f.face<0
    if jump:
        f.low=false
        f.guard=false
        f.vy=8.1
        f.vx=dx*3.72
        f.jump_face=f.face
        sounds.append("jump")
    elif not f.low:
        f.walk=dx
        f.x+=dx*(1.75 if f.guard else 2.55)

func ai():
    if training and dummy!=3:
        steer(cpu,-cpu.face if dummy>0 else 0,-1 if dummy==2 else 0,false)
        return
    var dist=absf(cpu.x-p.x)
    var danger=false
    for s in shots:
        if s.owner==0 and absf(cpu.x-s.x)<175: danger=true
    lag.append([p.move,p.age,p.y,dist,danger,p.low])
    if lag.size()<[18,11,7][difficulty]+(2-tier)*3: return
    var view=lag.pop_front()
    var boss=BOSS.PROFILES.get(stage,{})
    thought-=1
    var jump=false
    var cmd=-1
    if thought<=0 and not locked(cpu):
        thought=randi_range(6,13)+5*(2-difficulty)+3*(2-tier)-form
        plan=0
        ai_low=false
        var roll=randi_range(0,99)
        var attack=view[0]
        var punish=attack>=0 and view[1]>DATA[attack][0]+DATA[attack][1]
        if cpu.touch and cpu.move in [0,1,6,7] and view[3]<115:
            cmd=1 if cpu.move%3==0 else CHARGE
        elif view[4]:
            jump=roll<49
            plan=1 if jump else -1
        elif view[2]>15 and view[3]<124:
            cmd=RISE if roll<75 else 8
        elif attack>=0 and not punish and view[3]<134 and roll<41+difficulty*18:
            plan=-1
            ai_low=view[5]
            if roll<18: cmd=COUNTER
        elif cpu.meter>=100 and roll<70:
            cmd=SUPER
        elif form==2 and roll<27: cmd=BARRAGE
        elif form==1 and roll<38: cmd=CHARGE
        elif view[3]<105:
            if punish: cmd=2 if dist<85 else 4
            elif roll<12 and dist<63: cmd=THROW
            elif roll<26 and p.x>100 and p.x<730: plan=-1
            else:
                cmd=[0,1,4,7,9,11,21,0,1,4][randi()%10]
                if roll>44: cmd=boss.get("moves",PERSONALITY[mini(stage/3,9)]).pick_random()
                if cmd in [0,1,7]: thought=7
        elif view[3]<178 and roll<50: cmd=boss.get("moves",[CHARGE]).pick_random()
        elif roll<34+ai_style:
            cmd=boss.get("moves",[BOLT,BARRAGE,RIZZ,BOLT]).pick_random()
            if stage==23 and roll<18: cmd=RIZZ
        else:
            jump=roll>84
            plan=1
        if cpu.y>12 and dist<117: cmd=16
        if cmd==STANCE and (cpu.meter<40 or cpu.stance>0): cmd=CHARGE
        if cmd in [COUNTER,SWEEP,RISE,RUSH,THROW] and dist>210:
            cmd=-1
            plan=1
        if cmd>=0: begin(cpu,cmd,cpu.meter>=45 and cmd>=19 and cmd!=SUPER and roll<25)
    steer(cpu,cpu.face*plan,-1 if ai_low else 0,jump)

# Food is presentation metadata on the existing blockable projectiles.
func projectile(f,kind,h,speed,dmg,food_override=""):
    var food=""
    if stage==23 and f.side==1:
        food=food_override if not food_override.is_empty() else {BOLT:"porotta",BARRAGE:"beef",RIZZ:"combo",SUPER:"porotta"}.get(kind,"")
    shots.append({"owner":f.side,"kind":kind,"x":f.x+f.face*51,"y":h,"vx":f.face*speed,"power":dmg,"time":0,"food":food})
    if not food.is_empty():
        sounds.append("ikka_sizzle" if food=="beef" else ("ikka_clang" if food=="combo" else "ikka_flip"))
    else:
        sounds.append("parry" if kind!=RIZZ else "love")

func advance(f):
    for key in ["hit","safe","stun","block","counter","stance"]:
        f[key]=maxi(0,f[key]-1)
    if f.floor_time>0:
        f.floor_time-=1
        if f.floor_time==0: f.safe=7
    if f.stun==0 and f.floor_time==0: f.combo=0
    if f.move>=0:
        var id=f.move
        var row=DATA[id]
        f.age+=1
        var t=f.age-row[0]
        if t>=0 and t<row[1]:
            var power=roundi(row[3]*(1.35 if f.ex else 1.0))
            if id in [BOLT,RIZZ] and t==0:
                projectile(f,id,67,7.2 if f.ex else 4.7,power)
            if id==BARRAGE and t%9==0:
                projectile(f,id,36+t*3,5.6,power)
            if id==SUPER and t%7==0:
                if f.side==1:
                    var style=BOSS.PROFILES.get(stage,{}).get("super","projectile")
                    if style=="rush":
                        f.x+=f.face*12
                        projectile(f,id,67,8.1,power)
                    elif style=="slam":
                        projectile(f,SLAM,20,6.5,power)
                    elif style=="ghost":
                        projectile(f,MIRAGE,40+(t*13)%55,4.8,power)
                    elif style=="feast":
                        # Alternate porotta discs and beef fry at the same speed/damage as the existing super.
                        projectile(f,id,32+(t*13)%73,6.1,power,"porotta" if (t/7)%2==0 else "beef")
                    else: projectile(f,id,32+(t*13)%73,6.1,power)
                else:
                    f.touch=false
                    projectile(f,id,58+t%21,7.5,power)
            if id==STEP and t==0:
                var opponent=p if f.side else cpu
                f.x=clampf(opponent.x-opponent.face*83,40,790)
                f.safe=4
                sounds.append("parry")
            if id==STANCE and t==0:
                f.meter=maxi(0,f.meter-40)
                f.stance=240
                sounds.append("bell")
            if id==SLAM and t==0:
                projectile(f,id,20,5.2,power)
                sounds.append("heavy")
            if id==MIRAGE and t==0:
                projectile(f,id,62,3.5,power)
                f.x-=f.face*18
            if id==RUSH:
                f.x+=f.face*4.6
                if t==7: f.touch=false
            if id==BARRAGE and t==0 and f.side==1 and form==2:
                projectile(f,BOLT,105,7.5,65)
            if id==RISE and t==0: f.vy=6.0
            if id==CHARGE: f.x+=f.face*9
            if id==SWEEP: f.x+=f.face*4
            if id==RIZZ and f.side==1: f.x-=f.face*6
            if id==18 and f.touch: f.x-=f.face*1.5
        if t>=row[1]+row[2]: f.move=-1
    f.x+=f.vx
    if f.y>0 or f.vy!=0:
        f.y+=f.vy
        f.vy-=0.32
        if f.y<=0:
            f.y=0.0
            f.vy=0.0
            f.vx=0.0
            if f.move in range(12,18): f.move=-1
    else: f.vx*=0.69

func separate():
    p.x=clampf(p.x,39,791)
    cpu.x=clampf(cpu.x,39,791)
    var sign_x=1 if cpu.x>=p.x else -1
    var d=absf(p.x-cpu.x)
    if d>512:
        var mid=(p.x+cpu.x)*0.5
        p.x=mid-256*sign_x
        cpu.x=mid+256*sign_x
    elif d<48 and absf(p.y-cpu.y)<63:
        var mid=clampf((p.x+cpu.x)*0.5,63,767)
        p.x=mid-24*sign_x
        cpu.x=mid+24*sign_x

func ready_hit(f,v):
    if f.move<0 or f.touch or v.safe>0 or v.floor_time>0: return false
    var row=DATA[f.move]
    if f.age<row[0] or f.age>=row[0]+row[1] or row[4]==0 or (f.move>=SUPER and f.move!=RUSH): return false
    if f.move==THROW and (v.y>0 or locked(v)): return false
    var dx=(v.x-f.x)*f.face
    var high=f.y+row[5]
    var low_limit= -61 if f.y>0 and f.move in [15,16,17] else -15
    return dx>=low_limit and dx<=row[4]+18 and high-row[6]<=v.y+(74 if v.low else 108) and high+row[6]>=v.y

func impact(f,v,id,power):
    if v.safe>0 or v.floor_time>0: return
    if v.move==COUNTER and v.age>=3 and v.age<=20 and id<18:
        v.move=-1
        v.safe=16
        sounds.append("ikka_clang" if stage==23 and v.side==1 else "bell")
        impact(v,f,COUNTER,149)
        return
    var way=1 if v.x>=f.x else -1
    var level=DATA[id][7]
    var blocked=(v.guard or v.block>0) and v.move<0 and v.stun==0 and v.y==0 and level!=3 and (level==0 or (level==1)==v.low)
    if f.side==1:
        power=roundi(power*([0.55,0.83,1.03][difficulty]+0.04*tier-0.08+stage*0.003+form*0.04)*(1.15 if f.stance>0 else 1.0))
    var counter=v.move>=0 and v.age<DATA[v.move][0]
    var dmg=int(power*(1.2 if counter else 1.0)*maxf(0.38,1.0-v.combo*0.11))
    if blocked:
        dmg=int(power*0.14) if id>THROW else 0
        v.block=8+int(power/14)
        v.vx=way*3.7
        sounds.append("parry")
    else:
        v.combo+=1
        v.guard=false
        v.stun=12+int(power/9)+(5 if counter else 0)
        v.hit=9
        v.vx=way*(2.1+power/32.0)
        v.move=-1
        if id in [11,THROW,RISE,SWEEP,COUNTER] or v.y>0:
            v.floor_time=53
            v.vy=4.1
            v.vx=way*3.3
            if id==THROW:
                v.vx=way*5.2
        if counter: v.counter=22
        sounds.append("heavy" if dmg>=86 else "hit")
    if id!=SUPER: f.meter=mini(100,f.meter+(5 if blocked else 9))
    v.meter=mini(100,v.meter+(7 if blocked else 11))
    if gifts_on and not training:
        # Spend only charms earned on earlier contacts. Return cannot KO.
        if charm==2 and v==p and not blocked:
            dmg=maxi(0,dmg-80)
            charm=-1
            gift_note="SHIELD / HIT SOFTENED"
            note_time=70
        elif charm==3 and f==p and not blocked:
            dmg+=55
            charm=-1
            gift_note="ECHO / +55 DAMAGE"
            note_time=70
        elif charm==4 and v==p and blocked and cpu.hp>0:
            cpu.hp=maxi(1,cpu.hp-70)
            charm=-1
            gift_note="RETURN TO SENDER!"
            note_time=70
    v.hp=maxi(0,v.hp-dmg)
    if gifts_on and not training and gift_time>0 and p.hp>0:
        if f==p and not blocked: claim(id,false)
        elif v==p and blocked: claim(id,true)
    if f==p:
        stats=[dmg,stats[1]+dmg if v.combo>1 else dmg]
        if not training: score+=dmg*10
    if v.x<=44 or v.x>=786: f.vx=-way*3.1
    fx.append([v.x-16*way,v.y+(36 if v.low else 72),10,blocked,stage==23 and f.side==1 and id>=BOLT])
    freeze=4 if blocked else (9 if dmg>=90 else 6)

func tick(dx,dy,jump,buttons,held):
    if winner!=-1: return
    read_pad(dx,dy,buttons,held)
    if transform_time>0:
        transform_time-=1
        return
    if cinematic>0:
        cinematic-=1
        return
    if freeze>0:
        freeze-=1
        return
    elapsed+=1
    gift_tick()
    for f in [p,cpu]:
        if f.y==0 and f.move<0 and not locked(f):
            f.face=1 if (cpu.x-p.x)*(1-2*f.side)>0 else -1
    if pending>=0 and elapsed<=expire and begin(p,pending,enhance): pending=-1
    steer(p,dx,dy,jump)
    ai()
    advance(p)
    advance(cpu)
    separate()
    for i in range(fx.size()-1,-1,-1):
        fx[i][2]-=1
        if fx[i][2]<=0: fx.remove_at(i)
    var first=ready_hit(p,cpu)
    var second=ready_hit(cpu,p)
    var other=cpu.move
    if first:
        p.touch=true
        impact(p,cpu,p.move,roundi(DATA[p.move][3]*(1.35 if p.ex else 1.0)))
    if second:
        cpu.touch=true
        impact(cpu,p,other,DATA[other][3])
    for i in range(shots.size()-1,-1,-1):
        var s=shots[i]
        s.time+=1
        s.x+=s.vx
        if s.kind==RIZZ: s.y+=sin(s.time*0.14)*2
        var v=cpu if s.owner==0 else p
        if absf(s.x-v.x)<35 and s.y>v.y-11 and s.y<v.y+(83 if v.low else 118) and v.floor_time==0:
            impact(p if s.owner==0 else cpu,v,s.kind,s.power)
            shots.remove_at(i)
        elif s.x<0 or s.x>830: shots.remove_at(i)
    if stage==29 and form<2 and p.hp>0 and (cpu.hp<=0 or (clock<=1 and p.hp>cpu.hp)):
        form+=1
        cpu.hp=1000
        p.hp=mini(1000,p.hp+280)
        clock=5940
        cpu.meter=mini(100,cpu.meter+32)
        cpu.safe=14
        cpu.stun=0
        cpu.floor_time=0
        cpu.move=-1
        transform_time=46
        shots.clear()
        sounds.append("super")
    if training:
        if cpu.combo==0: cpu.hp=1000
        p.hp=1000
        p.meter=100
        return
    clock-=1
    if clock<=0 or p.hp<=0 or cpu.hp<=0:
        winner=2 if p.hp==cpu.hp else (0 if p.hp>cpu.hp else 1)
        sounds.append("super")

func pose(f):
    if f.floor_time>0:
        if f.floor_time>36: return 17
        if f.floor_time>12: return 18
        return 5
    if f.stun>0: return 16
    if f.block>0: return 5 if f.low else 15
    if f.move>=0:
        var m=DATA[f.move]
        var frames=m[8]
        var center=frames.size()/2
        if f.age<m[0]: return frames[mini(center-1,f.age*center/m[0])]
        if f.age<m[0]+m[1]: return frames[center]
        return frames[mini(frames.size()-1,center+1+(f.age-m[0]-m[1])*center/m[2])]
    if f.y>0: return 9 if f.vy>0 else 10
    if f.low: return 5
    if f.walk!=0: return [1,0,10,0][elapsed/6%4]
    return [0,0,1,0,15,0][(elapsed/10+f.side*2)%6]

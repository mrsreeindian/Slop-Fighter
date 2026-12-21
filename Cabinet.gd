extends "res://Hardware.gd"
const INK=Color("100e21")
const MILK=Color("fff4d4")
const HOT=Color("fc394e")
const GOLD=Color("ffcb43")
const ICE=Color("67f2ee")
const ABC="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-./!?+':<>#"
const FONT=[
"0e11111f111111","1e11111e11111e","0f10101010100f","1e11111111111e","1f10101e10101f","1f10101e101010",
"0f10101711110f","1111111f111111","1f04040404041f","0702020212120c","11121418141211","1010101010101f",
"111b1515111111","11191513111111","0e11111111110e","1e11111e101010","0e11111115120d","1e11111e141211",
"0f10100e01011e","1f040404040404","1111111111110e","11111111110a04","1111111515150a","11110a040a1111",
"11110a04040404","1f01020408101f","0e11131519110e","040c040404040e","1e01010e10101f","1e01010e01011e",
"02060a121f0202","1f10101e01011e","0e10101e11110e","1f010204080808","0e11110e11110e","0e11110f01010e",
"0000001f000000","00000000000606","01010204081010","04040404040004","0e110102040004","0004041f040400",
"04040800000000","00040000000400","02040810080402","08040201020408","0a0a1f0a1f0a0a"]
var chars={}
var sheets=[preload("res://art/shadow.png"),preload("res://art/ikka.png")]
var discs=[preload("res://art/shadow_shot.png"),preload("res://art/ikka_shot.png")]
var street=preload("res://art/street.png")
var sim=preload("res://Duel.gd").new()
var names=["FESTIVE SHADOW","RASHEED IKKA"]
var frame=0
var cam=95.0
var wins=[0,0]
var mode="title"
var age=0
var show_log=false
var round_no=1
var selected=0
var paused_from=""
var arena_id=7
var fight_number=1
var enemy_color=Color.WHITE
var intro=""
var outcome=""
var reply=""
var super_name=""
var reduced_flash=false
# Local screen edges in the fixed combat coordinate system.
var view_bounds=Rect2(0,0,640,360)
var hud_bounds=Rect2(0,0,640,360)

func fill_view(color):
    draw_rect(view_bounds.grow(2),color)


func build_font():
    for i in ABC.length():
        var bitmap=Image.create(5,7,false,Image.FORMAT_RGBA8)
        for y in 7:
            var row=FONT[i].substr(2*y,2).hex_to_int()
            for x in 5:
                if row & (16>>x): bitmap.set_pixel(x,y,Color.WHITE)
        chars[ABC[i]]=ImageTexture.create_from_image(bitmap)

func rect(x,y,w,h,c):
    if w>0: draw_rect(Rect2(round(x),round(y),round(w),round(h)),c)

func say(message,x,y,k=1,c=MILK,align=0.5,shadow=true):
    var s=str(message).to_upper()
    var u=round(x-(s.length()*6-1)*k*align)
    for ch in s:
        if chars.has(ch):
            var r=Rect2(u,round(y),5*k,7*k)
            if shadow: draw_texture_rect(chars[ch],Rect2(r.position+Vector2(k,k),r.size),false,INK)
            draw_texture_rect(chars[ch],r,false,c)
        u+=6*k

func tag(s,y,k=3,c=GOLD):
    while s.length()*6*k+24>630 and k>1: k-=1
    var size=(s.length()*6-1)*k
    rect(308-size*0.5,y-6,size+24,7*k+14,INK)
    rect(308-size*0.5,y-7,size+24,2,HOT)
    say(s,320,y,k,c)

func region(img,x,y,w,h,src,color=Color.WHITE):
    draw_texture_rect_region(img,Rect2(round(x),round(y),w,h),src,color)

func sprite(side,idx,x,y,dir,k=1,tint=Color.WHITE):
    if side==1 and mode!="select":
        tint*=enemy_color
    draw_set_transform(Vector2(round(x),round(y)),0,Vector2(k*dir,k))
    region(sheets[side],-94,-126,208,128,Rect2(idx%5*208,idx/5*128,208,128),tint)
    draw_set_transform(Vector2.ZERO)

# Pixel food props are drawn in the same 640x360 coordinate system as the fight.
func porotta(x,y,scale=1.0,flip=1.0):
    region(discs[1],x-20*scale,y-9*scale*flip,40*scale,19*scale*flip,Rect2(2,4,40,19))

func beef_fry(x,y,k=1.0):
    # Dark fried edges, roasted highlights, curry leaves.
    for i in 5:
        var u=x+[-12,1,10,-6,7][i]*k
        var v=y+[-4,-7,2,6,8][i]*k
        rect(u-6*k,v-4*k,12*k,9*k,Color("391a1b"))
        rect(u-4*k,v-3*k,9*k,7*k,Color("80401f"))
        rect(u-4*k,v-3*k,6*k,2*k,Color("cf8640"))
        rect(u+3*k,v,3*k,3*k,Color("57291c"))
        if i%2==0: rect(u-2*k,v+2*k,4*k,2*k,Color("7da34d"))

func serving_plate(x,y,k=1.0):
    rect(x-25*k,y+8*k,50*k,5*k,Color("343349"))
    rect(x-29*k,y+4*k,58*k,6*k,Color("a7b2b0"))
    rect(x-24*k,y+1*k,48*k,6*k,Color("e1e3c8"))
    porotta(x-10*k,y-3*k,k*0.83)
    beef_fry(x+13*k,y-4*k,k*0.76)

func food_steam(x,y,phase,k=1.0):
    for j in 3:
        var h=posmod(phase+j*11,32)
        var u=x+(j-1)*9*k+sin(h*0.33)*4*k
        rect(u,y-h*k,2*k,4*k,Color(1,0.9,0.72,(1.0-h/32.0)*0.43))

func ikka_shop(shift):
    var x=420-shift*0.73-24
    rect(x-120,132,240,37,Color("301616"))
    rect(x-118,134,236,33,Color("6e2420"))
    rect(x-116,136,232,29,Color("3b201b"))
    say("IKKA'S THATTUKADA",x,140,2,GOLD)
    say("POROTTA / BEEF FRY",x,157,1,MILK)
    for i in [-1,1]:
        var counter=x+i*176
        rect(counter-35,238,70,5,Color("c6934c"))
        rect(counter-32,243,64,23,Color("402322"))
        rect(counter-27,246,54,13,Color("5d3021"))
        if i<0:
            for n in 3: porotta(counter,233-n*5,1.15)
        else:
            rect(counter-26,231,52,7,Color("45434b"))
            beef_fry(counter,224,1.25)
            food_steam(counter,224,frame/2)
        say("POROTTA" if i<0 else "BEEF FRY",counter,249,1,GOLD)

func food_projectile(s,x,y):
    if s.food=="porotta":
        porotta(x,y,1.15,0.65+0.35*absf(cos(s.time*0.22)))
        for i in 3:
            rect(x-sign(s.vx)*(24+7*i),y+i-2,5,2,Color("ffcb4388"))
    elif s.food=="beef":
        beef_fry(x,y,1.1)
        for i in 3:
            rect(x-sign(s.vx)*(20+i*6),y-2-i*3,3,3,Color("d7965288"))
        food_steam(x,y,s.time)
    else:
        serving_plate(x,y)
        food_steam(x,y-8,s.time)

# Extend each background layer beyond the classic frame with mirrored source
# strips. Sampling is 1:1 in logical pixels; no character or artwork distortion.
func background_band(x0:int,x1:int,y0:int,y1:int,source_x:int,source_y:int,strip_top:int,strip_height:int):
    var tw=street.get_width()
    var y=y0
    while y<y1:
        var iy=source_y+y-strip_top
        var my=posmod(iy,2*strip_height)
        var fy=my>=strip_height
        var sy=2*strip_height-1-my if fy else my
        var dh=mini(y1-y,sy+1 if fy else strip_height-sy)
        var x=x0
        while x<x1:
            var mx=posmod(x+source_x,2*tw)
            var fx=mx>=tw
            var sx=2*tw-1-mx if fx else mx
            var dw=mini(x1-x,sx+1 if fx else tw-sx)
            draw_set_transform(Vector2(x+dw if fx else x,y+dh if fy else y),0,Vector2(-1 if fx else 1,-1 if fy else 1))
            var src=Rect2(sx-dw+1 if fx else sx,strip_top+sy-dh+1 if fy else strip_top+sy,dw,dh)
            draw_texture_rect_region(street,Rect2(0,0,dw,dh),src)
            x+=dw
        y+=dh
    draw_set_transform(Vector2.ZERO)

func backdrop(scroll):
    var shift=roundi(scroll)
    var left=floori(view_bounds.position.x)-2
    var right=ceili(view_bounds.end.x)+2
    var top=floori(view_bounds.position.y)-2
    var bottom=ceili(view_bounds.end.y)+2
    var wall_x=roundi(shift*0.73+24)
    # Sky extension reuses only the upper artwork. Street extension reuses
    # the floor, keeping the original wall/kerb horizon at y=286.
    if top<0: background_band(left,right,top,0,wall_x,15,0,70)
    background_band(left,right,0,286,wall_x,15,0,301)
    background_band(left,right,286,bottom,shift,15,301,street.get_height()-301)
    # Tone down far-away mirrored scenery on extreme aspect ratios. This
    # remains textured rather than masking the extra area with black bars.
    for y in range(top,-48,8):
        rect(left,y,right-left,mini(8,-48-y),Color(0.04,0.05,0.13,clampf((-y-48)/240.0,0.0,0.72)))
    for y in range(408,bottom,8):
        rect(left,y,right-left,mini(8,bottom-y),Color(0.04,0.05,0.13,clampf((y-408)/240.0,0.0,0.72)))
    for x in range(left,-96,8):
        rect(x,top,mini(8,-96-x),bottom-top,Color(0.04,0.05,0.13,clampf((-x-96)/280.0,0.0,0.56)))
    for x in range(736,right,8):
        rect(x,top,mini(8,right-x),bottom-top,Color(0.04,0.05,0.13,clampf((x-736)/280.0,0.0,0.56)))
    if sim.stage==23 and mode in ["versus","round","fight","ko","win","continue","result","pause"]:
        ikka_shop(shift)
    for j in (23 if arena_id==7 else 0):
        var x=235+24*j-shift*0.73-24
        if (frame/17+j)%4==0:
            rect(x,138+sin(j*1.9)*3,3,3,GOLD)
    for i in 35:
        var x=fposmod(i*87.7-shift*1.16,640)
        var y=291+(i*13)%67
        rect(x,y,5+4*sin(frame*0.05+i),1,Color("ffb96377") if i%3==0 else Color("7395f752"))
    for i in (44 if arena_id in [0,9] else 12):
        var x=fposmod(i*137+frame*0.22-shift*1.1,640)
        var y=fposmod(i*111+frame*(0.19+0.2*(i%3)),331)
        if arena_id in [0,9]: rect(x,y,1+i%2,1+i%2,Color("ffeacaab"))
        elif i%3==frame/26%3: rect(x,80+fposmod(y,160),1,1,Color("ffca5577"))

func gift_hud():
    if sim.training or not sim.gifts_on or sim.cinematic>0 or sim.transform_time>0: return
    var y=hud_bounds.position.y+60
    if sim.charm>=0:
        var status=["","","SHIELD -80","ECHO +55","BLOCK TO RETURN"][sim.charm]
        say(status,hud_bounds.position.x+20,hud_bounds.end.y-40,1,ICE,0)
    if sim.gift_time<=0 and sim.note_time<=0: return
    var text=sim.gift_note
    var tint=GOLD
    if sim.gift_time>0:
        text="%s > %s   OR   %s > %s"%[sim.TASKS[sim.offer[0]],sim.GIFTS[sim.rewards[0]],sim.TASKS[sim.offer[1]],sim.GIFTS[sim.rewards[1]]]
        if sim.gift_time<=90: tint=HOT
    var width=maxi(154,text.length()*6+30)
    var x=320-width/2
    rect(x,y,width,17,INK)
    rect(x+5,y+6,11,8,HOT)
    rect(x+4,y+4,13,3,HOT)
    rect(x+9,y+3,3,11,GOLD)
    rect(x+6,y+2,3,2,GOLD)
    rect(x+12,y+2,3,2,GOLD)
    say(text,328,y+4,1,MILK)
    rect(x,y+15,width*(float(sim.gift_time)/sim.OFFER_TIME if sim.gift_time>0 else 1.0),2,tint)

func hud():
    var left=hud_bounds.position.x
    var right=hud_bounds.end.x
    var top=hud_bounds.position.y
    var bottom=hud_bounds.end.y
    var middle=(left+right)*0.5
    var bar=mini(400,floori((right-left-116)*0.5))
    var meter=mini(260,roundi(bar*176.0/262.0))
    for side in 2:
        var f=[sim.p,sim.cpu][side]
        var x=left+19 if side==0 else right-22-bar
        var w=roundi(f.hp*bar/1000.0)
        rect(x-3,top+22,bar+6,18,INK)
        rect(x-1,top+24,bar+2,14,MILK)
        rect(x,top+25,bar,12,Color("822032"))
        var start=x+(bar-w if side==0 else 0)
        rect(start,top+25,w,12,GOLD if f.hp>225 else HOT)
        rect(start,top+25,w,3,Color("fff2a0"))
        rect(start,top+35,w,2,Color("cb6927"))
        say(names[side],x+side*bar,top+5,2 if names[side].length()<=22 else 1,MILK,side)
        for n in 2:
            var u=x+(bar-7-13*n if side==0 else 6+13*n)
            draw_circle(Vector2(u,top+48),6,INK)
            draw_circle(Vector2(u,top+48),4,GOLD if n<wins[side] else Color("654153"))
        var a=left+18 if side==0 else right-18-meter
        rect(a-2,bottom-28,meter+4,16,INK)
        rect(a,bottom-26,meter,12,Color("372a52"))
        var width=roundi(f.meter*meter/100.0)
        rect(a+(meter-width if side else 0),bottom-26,width,12,ICE if width<meter else GOLD)
        for j in 4: rect(a+roundi(meter*(j+1)/5.0),bottom-26,1,12,INK)
        say(("FEAST" if side==1 and sim.stage==23 else "AURA") if f.meter<100 else "MAX",a+meter*0.5,bottom-24,1,MILK)
        if f.combo>=2: say(str(f.combo)+" HIT",right-44 if side else left+44,top+66,2,GOLD,side)
        if f.stance>0: say("MASS MODE",x+side*bar,top+59,1,GOLD,side)
    rect(middle-31,top+3,62,46,INK)
    rect(middle-31,top+3,62,2,HOT)
    say("--" if sim.training else "%02d"%ceili(sim.clock/60.0),middle,top+10,5,MILK if sim.clock>600 else HOT)
    say("%07d"%sim.score,left+20,top+45,1,MILK,0)
    if sim.stage==29: say("FORM "+str(sim.form+1)+"/3",middle,top+52,1,GOLD)
    if show_log or sim.training:
        for i in sim.history.size():
            rect(left+10,top+74+14*i,37,12,INK)
            say(sim.history[i],left+13,top+76+14*i,1,ICE,0)
    if sim.training and sim.p.move>=0:
        var data=sim.DATA[sim.p.move]
        say("FRAME %02d   %02d/%02d/%02d"%[sim.p.age,data[0],data[1],data[2]],middle,top+52,1,ICE)
    if sim.training:
        say("DMG %03d   COMBO %03d"%sim.stats,middle,bottom-23,1)
        say(["IDLE","HIGH GUARD","LOW GUARD","FIGHT"][sim.dummy],right-20,top+45,1,ICE,1)

# Stage-specific attack and food effects share the normal combat renderer.
func arena():
    var shake=sim.freeze%3-1 if sim.freeze>4 and mode=="fight" and not reduced_flash else 0
    var offset=cam+shake
    backdrop(offset)
    var move_labels=sim.BOSS.MOVE_NAMES.get(sim.stage,{})
    if move_labels.has(sim.cpu.move) and sim.cpu.age<24:
        var label=move_labels[sim.cpu.move]
        if sim.stage==23:
            rect(207,hud_bounds.end.y-29,226,18,INK)
            say(label,320,hud_bounds.end.y-24,1,GOLD)
        else: say(label,hud_bounds.end.x-24,hud_bounds.position.y+67,1,GOLD,1)
    if sim.cinematic>0: fill_view(Color("180c3277") if reduced_flash else Color("180c32c9"))
    if sim.form==2: fill_view(Color("6f103855"))
    for f in [sim.cpu,sim.p]:
        var x=f.x-offset
        var y=316-f.y
        rect(x-43,310,86,7,Color("0e0e23b8"))
        rect(x-33,317,66,3,Color("0e0e2399"))
        var idx=sim.pose(f)
        if mode=="ko" and sim.winner<2:
            if sim.winner!=f.side:
                idx=16 if age<9 else (17 if age<32 else 18)
                x=clamp(x-f.face*min(age,32)*1.4,72,568)
                y=316-abs(sin(PI*min(32,age)/32))*46
            elif age>38:
                idx=19
                y=316+(age/5%2)*2
        if f.ex and f.move>=0:
            sprite(f.side,idx,x-9*f.face,y,f.face,1,Color("59cbff77"))
        if f.stance>0:
            sprite(f.side,idx,x-3*f.face,y,f.face,1,Color("ffd65d66"))
        if f.move==sim.STEP and f.age<14:
            sprite(f.side,idx,x-30*f.face,y,f.face,1,Color("9b83d877"))
        if f.move==sim.MIRAGE:
            sprite(f.side,idx,x+46*f.face,y,f.face,1,Color("a0a4ff77"))
        sprite(f.side,idx,x,y,f.face,1,Color("ffb3b3") if f.hit>3 else Color.WHITE)
        if sim.stage==23 and f.side==1 and f.move in [sim.BOLT,sim.BARRAGE,sim.RIZZ,sim.COUNTER,sim.SUPER] and f.age<sim.DATA[f.move][0]:
            var px=x+f.face*43
            if f.move in [sim.BOLT,sim.COUNTER]: porotta(px,y-76,0.8)
            elif f.move==sim.BARRAGE: beef_fry(px,y-76,0.8)
            else: serving_plate(px,y-76,0.8)
    for s in sim.shots:
        var x=s.x-offset
        var y=316-s.y
        if not s.get("food","").is_empty():
            food_projectile(s,x,y)
        elif s.kind==sim.SLAM:
            for j in range(5):
                var h=6+int(abs(sin((s.time+j)*0.4))*14)
                rect(x-24+j*9,y-h,7,h,GOLD if j%2 else MILK)
        elif s.kind==sim.MIRAGE:
            draw_circle(Vector2(x,y),12,Color("a484de99"))
            draw_arc(Vector2(x,y),17,0,TAU,12,ICE,2)
        else:
            draw_set_transform(Vector2(round(x),round(y)),0,Vector2(sign(s.vx),1))
            var hue=Color("d97b51") if s.kind==25 else Color.WHITE
            if s.owner==1: hue=Color.from_hsv(arena_id*0.1,0.65,1.0)
            draw_texture(discs[0],Vector2(-23,-20),hue)
            draw_set_transform(Vector2.ZERO)
    for spark in sim.fx:
        for i in 12:
            var v=Vector2.from_angle(i*PI/6)
            var center=Vector2(spark[0]-offset,316-spark[1])
            var radius=33-spark[2]*3
            draw_line(center+v*radius,center+v*(radius+spark[2]*(2+i%2)),ICE if spark[3] else (GOLD if i%2 else MILK),3)
            if spark.size()>4 and spark[4] and not spark[3]:
                var crumb=center+v*(radius+15)
                rect(crumb.x,crumb.y,4,3,Color("a45b27") if i%2 else GOLD)
    hud()
    if mode=="fight":
        draw_banter()
        gift_hud()
    if mode=="round":
        if age<58: tag("ROUND "+str(round_no),125,4)
        else: tag("FIGHT!",122,5,HOT)
    if mode=="ko":
        tag("DRAW" if sim.winner==2 else ("K.O." if sim.clock>0 else "TIME UP"),109,5,HOT)
    if sim.transform_time>0:
        for i in 23:
            var v=Vector2.from_angle(i*TAU/23)
            var center=Vector2(sim.cpu.x-offset,245)
            draw_line(center+v*(50+sim.transform_time),center+v*145,GOLD if sim.form==1 else HOT,2)
        tag(names[1],88)
    if sim.cinematic>0 and mode=="fight":
        for i in 14:
            var p=posmod(i*93+sim.cinematic*17,760)-120
            rect(p,118+9*i,70+i*2,2,Color("ffd96088"))
        sprite(sim.director,2,300,333,1 if sim.director==0 else -1,1.8)
        if sim.stage==23 and sim.director==1:
            for i in 6:
                var theta=i*TAU/6+sim.cinematic*0.055
                var p=Vector2(320,220)+Vector2(cos(theta)*172,sin(theta)*72)
                if i%2==0: porotta(p.x,p.y,1.2)
                else: beef_fry(p.x,p.y,1.2)
            serving_plate(320,267,1.25)
        tag(super_name if sim.director else "INFINITE CHRISTMAS",88,3)

func match_banter():
    return []

func draw_banter():
    var lines=match_banter()
    if lines.is_empty(): return
    var speaker=str(lines[0])
    var line=str(lines[1])
    var scale=2 if line.length()<47 else 1
    var width=maxi(speaker.length()*6,line.length()*6*scale)+24
    var left=floori((640-width)/2.0)
    rect(left,hud_bounds.position.y+79,width,40,Color("100e21ed"))
    rect(left,hud_bounds.position.y+79,width,2,ICE if speaker==names[0] else HOT)
    say(speaker,320,hud_bounds.position.y+86,1,ICE if speaker==names[0] else GOLD)
    say(line,320,hud_bounds.position.y+99,scale,MILK)

func portraits(victor=-1):
    backdrop(95)
    fill_view(Color("150c23bd"))
    if victor<0:
        tag("SECRET CHALLENGER" if sim.stage==30 else "%02d / BOSS"%fight_number,14,2)
        sprite(0,0,129,340,1,2)
        sprite(1,0,511,340,-1,2)
        say("VS",320,141,8,HOT)
        say(names[0],126,62,2)
        say(names[1],511,62,2 if names[1].length()<21 else 1)
    else:
        sprite(victor,19,320,317+age/6%2*2,1,2)
        tag(names[victor]+" WINS",25,3)
    if sim.stage==23:
        if victor<0:
            serving_plate(320,243,1.6)
            food_steam(320,231,age/2,1.4)
            say("CHRISTMAS COMBO",320,273,1,GOLD)
        else:
            for u in [112,528]:
                serving_plate(u,270,1.45)
                food_steam(u,260,age/2)
            say("SOLD OUT" if victor==0 else "FULL PLATE / FULL POWER",320,282,1,GOLD)
    rect(0,301,640,59,INK)
    var line=intro if victor<0 else (outcome if victor else reply)
    say(line,320,311,2 if line.length()<52 else 1,GOLD)
    if victor<0 and sim.gifts_on:
        say("SECRET SANTA / LAND ONE SHOWN MOVE TO CLAIM ITS GIFT",320,335,1,ICE)
        say("PRESS START",320,347,1)
    else: say("PRESS START",320,338,1)

func title_art():
    backdrop(80+sin(frame*0.012)*65)
    fill_view(Color("0708199e"))
    sprite(0,[0,1,0,15][frame/17%4],78,324,1,2)
    sprite(1,[1,0,15,0][frame/17%4],552,324,-1,2)
    say("SLOP",320,21,8,MILK)
    say("FIGHTER",320,85,8,HOT)
    rect(191,153,258,2,GOLD)
    say("CHRISTMAS  /  ARCADE EDITION",320,163,1,GOLD)
    say("THE LAST BRAIN CELL FIGHTS BACK",320,176,1,MILK)
    for j in 26:
        var x=8+j*24
        var y=6+roundi(sin(j*0.6)*4)
        rect(x,y,3,3,Color("ffe9ab") if (frame/15+j)%4==0 else (HOT if j%2 else Color("40975b")))

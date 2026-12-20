extends "res://Tour.gd"
const ACTIONS=["LEFT","RIGHT","JUMP","CROUCH","LP","MP","HP","LK","MK","HK","START","PAUSE","TRIPLE P","TRIPLE K"]
const KEYS=["A","D","W","S","J","K","L","U","I","O","Enter","Escape","Q","E"]
const PAD=["P14","P15","P12","P13","P2","P3","P10","P0","P1","RT","P6","P4","P9","LT"]
const MENU=["ARCADE","STAGE SELECT","TRAINING","MOVE LIST","OPTIONS","HIGH SCORES","CREDITS","EXIT"]
const SETTINGS=["DIFFICULTY","STICK ZONE","TRIGGER","RUMBLE","INPUT LOG","VOLUME","KEYBOARD","GAMEPAD","DEFAULTS","BACK","REDUCED FLASH","FULLSCREEN","RESOLUTION","PIXEL SCALE"]
const OPT=[1,3,4,6,0,6,0,0,0,0]
const RESOLUTIONS=[Vector2i(1280,720),Vector2i(640,480),Vector2i(800,600),Vector2i(1024,768),Vector2i(1280,800),Vector2i(1366,768),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(1920,1200),Vector2i(2560,1080),Vector2i(2560,1440),Vector2i(3440,1440),Vector2i(3840,2160)]
var applied_display=Vector3i(-1,-1,-1)
const GUIDE=["A D  WALK / HOLD AWAY TO GUARD","W  JUMP   S  CROUCH / LOW BLOCK","J K L  PUNCH    U I O  KICK","LP + LK  THROW","DOWN DF F + P  FROSTBOLT","F DOWN DF + P  UPPERCUT","DOWN DB B + K  SANTA SWEEP","HOLD B THEN F + P  SILENT NIGHT","TWO P OR K  EX SPECIAL / 40","QCF QCF + P OR 3P  SUPER / 100"]
var keys=KEYS.duplicate()
var pad=PAD.duplicate()
var opt=OPT.duplicate()
var scores=[]
var bind=false
var pad_mode=false
var return_to="title"
var results=0
var profile="user://arcade.cfg"
var choosing_training=false

func boot():
    build_font()
    var file=ConfigFile.new()
    if file.load(profile)==OK:
        keys=file.get_value("keys","kb",keys)
        pad=file.get_value("keys","pad",pad)
        opt=file.get_value("keys","settings",opt)
        scores=file.get_value("keys","scores",[])
        unlocked=file.get_value("keys","next",0)
        mark=file.get_value("keys","points",0)
        secret_unlocked=file.get_value("keys","secret_unlocked",false)
        secret_pending=file.get_value("keys","secret_pending",false)
        chapter_continues=file.get_value("keys","chapter_continues",0)
    if keys.size()!=KEYS.size(): keys=KEYS.duplicate()
    if pad.size()!=PAD.size(): pad=PAD.duplicate()
    while opt.size()<OPT.size(): opt.append(OPT[opt.size()])
    unlocked=clampi(unlocked,0,29)
    apply_settings()
    sim.reset()
    load_stage(23)

func apply_settings():
    sim.difficulty=opt[0]
    stick_zone=opt[1]*0.1
    trigger_zone=opt[2]*0.1
    show_log=bool(opt[4])
    reduced_flash=bool(opt[6])
    apply_display()
    var file=ConfigFile.new()
    file.set_value("keys","kb",keys)
    file.set_value("keys","pad",pad)
    file.set_value("keys","settings",opt)
    file.set_value("keys","scores",scores)
    file.set_value("keys","next",unlocked)
    file.set_value("keys","points",mark)
    file.set_value("keys","secret_unlocked",secret_unlocked)
    file.set_value("keys","secret_pending",secret_pending)
    file.set_value("keys","chapter_continues",chapter_continues)
    if file.save(profile)!=OK: push_warning("Save directory unavailable")

func apply_display():
    opt[7]=clampi(int(opt[7]),0,1)
    opt[8]=clampi(int(opt[8]),0,RESOLUTIONS.size()-1)
    opt[9]=clampi(int(opt[9]),0,1)
    if DisplayServer.get_name()=="headless": return
    var desired=Vector3i(opt[7],opt[8],opt[9])
    if desired==applied_display: return
    var window=get_window()
    window.min_size=Vector2i(320,180)
    window.content_scale_stretch=Window.CONTENT_SCALE_STRETCH_INTEGER if opt[9] else Window.CONTENT_SCALE_STRETCH_FRACTIONAL
    if desired.x!=applied_display.x:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if opt[7] else DisplayServer.WINDOW_MODE_WINDOWED)
    if not opt[7] and (desired.x!=applied_display.x or desired.y!=applied_display.y):
        var usable=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
        var target=RESOLUTIONS[opt[8]]
        if usable.size.x>0 and usable.size.y>0:
            var available=Vector2i(maxi(320,usable.size.x-32),maxi(180,usable.size.y-80))
            var factor=minf(1.0,minf(float(available.x)/target.x,float(available.y)/target.y))
            target=Vector2i(Vector2(target)*factor)
        DisplayServer.window_set_size(target)
        if usable.size.x>0 and usable.size.y>0:
            DisplayServer.window_set_position(usable.position+(usable.size-target)/2)
    applied_display=desired

func down(i):
    return held.has(keys[i]) or held.has(pad[i])
func tap(i):
    return pressed.has(keys[i]) or pressed.has(pad[i])
func sound(id,vol=1.0):
    if opt[5]>0: play_audio(id,vol*opt[5]*0.1)
func go(dest):
    age=0
    selected=0
    bind=false
    mode=dest
func match_start(training=false):
    load_stage(stage)
    sim.training=training
    sim.score=tour_score if arcade else 0
    wins=[0,0]
    round_no=1
    sim.reset()
    cam=95
    go("fight" if training else "versus")
    sound("bell")
func options():
    if mode=="pause":
        return ["RESUME","RESET","DUMMY","MOVE LIST","OPTIONS","QUIT MATCH"] if sim.training else ["RESUME","REMATCH","MOVE LIST","OPTIONS","QUIT MATCH"]
    if mode=="settings": return SETTINGS
    if mode=="bind": return ACTIONS
    if mode=="result": return ["REMATCH","TITLE"]
    return MENU
func key_input():
    var raw=pressed[0]
    if raw=="Escape":
        bind=false
        return
    var is_pad=(raw.begins_with("P") and raw.substr(1).is_valid_int()) or raw in ["LT","RT"]
    if is_pad!=pad_mode: return
    var arr=pad if pad_mode else keys
    var old=arr.find(raw)
    if old!=-1: arr[old]=arr[selected]
    arr[selected]=raw
    bind=false
    apply_settings()

func step():
    frame+=1
    age+=1
    if frame==100 and OS.get_cmdline_user_args().has("--smoke-test"):
        leave()
        return
    if bind:
        if pressed.size(): key_input()
        return
    var ok=tap(10) or pressed.has("Enter") or pressed.has("P0")
    var back=tap(11) or pressed.has("Escape") or pressed.has("P1")
    var period=[15,12,16,11,13,10,15,12,11,10,14][arena_id]
    if mode in ["title","versus","round","fight","win"] and frame%period==0:
        var beat=frame/period
        var index=(beat*(1+2*(arena_id%3)))%16
        var note=[0,3,7,3,10,7,8,5,0,3,7,10,8,7,5,2][index]
        sound("n"+str((note+5*arena_id)%12),0.31)
        if beat%2==0: sound("kick" if beat%4==0 else "snare",0.54)
        if beat%8==7: sound("bell",0.15)
        if beat%4==0: sound("n"+str((arena_id*5+beat/4%3*3)%12),0.25)
    if mode=="select":
        if back:
            load_stage(23)
            go("title")
            return
        var turn=int(tap(3) or pressed.has("Down"))-int(tap(2) or pressed.has("Up"))
        turn+=10*(int(tap(1) or pressed.has("Right"))-int(tap(0) or pressed.has("Left")))
        selected=posmod(selected+turn,31 if secret_unlocked else 30)
        if turn: sound("tap")
        if stage!=selected: load_stage(selected)
        if ok:
            arcade=false
            match_start(choosing_training)
        return
    if mode=="intro":
        if ok or age>=675:
            stage=0
            match_start()
        return
    if mode=="secret_offer":
        if ok:
            stage=30
            match_start()
        elif back or age>=600:
            secret_pending=false
            apply_settings()
            stage=24
            match_start()
        return
    if mode=="gift":
        if ok and age>110:
            sound("super")
            go("dance")
        return
    if mode=="dance":
        if age%9==0:
            sound("n"+str([0,4,7,9,2,7,11,5][age/9%8]))
            sound("kick" if age%18==0 else "snare",0.45)
        if age>=515 or ok:
            return_to="title"
            go("credits")
        return
    if mode=="fight":
        if tap(11) or pressed.has("Escape") or pressed.has("P6"):
            go("pause")
            return
        if sim.training and pressed.has("Enter"):
            sim.reset()
        var buttons=0
        var hold=0
        for i in 6:
            if tap(i+4): buttons|=1<<i
            if down(i+4): hold|=1<<i
        if tap(12): buttons|=7
        if tap(13): buttons|=56
        if down(12): hold|=7
        if down(13): hold|=56
        sim.tick(int(down(1))-int(down(0)),int(down(2))-int(down(3)),tap(2),buttons,buttons|hold)
        form_change()
        cam=clampf(lerpf(cam,(sim.p.x+sim.cpu.x)*0.5-320,0.2),0,190)
        cam=clampf(cam,maxf(0,maxf(sim.p.x,sim.cpu.x)-589),minf(190,minf(sim.p.x,sim.cpu.x)-51) if minf(sim.p.x,sim.cpu.x)>51 else 0)
        for cue in sim.sounds:
            sound(cue)
            if cue in ["hit","heavy"] and opt[3]>0: rumble(opt[3]*0.09)
        sim.sounds.clear()
        if sim.winner>=0:
            if sim.winner<2: wins[sim.winner]+=1
            if stage==29 and sim.winner<2: wins[sim.winner]=2
            go("ko")
        return
    if mode=="versus":
        if age==1 and stage%3==2: sound("n"+str(arena_id))
        if age>204 or ok: go("round")
        return
    if mode=="round":
        if age==1: sound(["round1","round2","final"][mini(round_no,3)-1])
        if age==58: sound("fight")
        if age>=89: go("fight")
        return
    if mode=="ko":
        if age==1 and sim.clock>0: sound("ko")
        if age==47 and sim.winner==1 and stage==23: sound("laugh")
        if age>120 or (age>55 and ok):
            if wins.max()>=2:
                results=wins.find(2)
                if results==0:
                    if arcade:
                        tour_score=sim.score+1000
                        if stage==30:
                            secret_unlocked=true
                            secret_pending=false
                            tour_score+=69420
                            unlocked=24
                        else:
                            unlocked=0 if stage==29 else stage+1
                            if stage==20: chapter_continues=0
                            if stage==23 and chapter_continues==0:
                                secret_pending=true
                        mark=tour_score if unlocked>0 else 0
                    scores.append(sim.score+1000)
                    scores.sort()
                    scores.reverse()
                    if scores.size()>8: scores.resize(8)
                    apply_settings()
                go("win")
            else:
                round_no+=1
                sim.reset(sim.p.meter,sim.cpu.meter)
                form_change()
                cam=95
                go("round")
        return
    if mode=="win":
        if age>184 or ok:
            if results: go("continue")
            elif stage==29 and arcade:
                load_stage(29)
                go("gift")
            elif arcade and stage==23 and secret_pending:
                go("secret_offer")
            elif arcade and stage==30:
                stage=24
                match_start()
            elif arcade:
                stage+=1
                match_start()
            else: go("result")
        return
    if mode=="continue":
        if ok:
            if arcade and stage in [21,22,23]:
                chapter_continues+=1
                apply_settings()
            match_start()
        elif age>=600 or back:
            if arcade and stage==30:
                secret_pending=false
                apply_settings()
                stage=24
                match_start()
            else: go("title")
        elif age%60==0: sound("tap")
        return
    if mode in ["scores","moves","credits"]:
        if ok or back: go(return_to)
        return
    if back:
        if mode=="bind": go("settings")
        elif mode=="settings": go(return_to)
        elif mode=="pause": go("fight")
        else: go("title")
        return
    var rows=options()
    var delta=int(tap(3) or pressed.has("Down"))-int(tap(2) or pressed.has("Up"))
    selected=posmod(selected+delta,rows.size())
    if delta: sound("tap")
    if mode=="settings" and selected<6:
        var d=int(tap(1) or pressed.has("Right") or ok)-int(tap(0) or pressed.has("Left"))
        if d:
            var base=1 if selected in [1,2] else 0
            opt[selected]=base+posmod(opt[selected]-base+d,[3,8,8,11,2,11][selected])
            apply_settings()
        return
    if mode=="settings" and selected in [10,11] and (ok or tap(0) or tap(1)):
        opt[selected-4]=1-opt[selected-4]
        apply_settings()
        return
    if mode=="settings" and selected in [12,13]:
        var d=int(tap(1) or pressed.has("Right") or ok)-int(tap(0) or pressed.has("Left"))
        if d:
            if selected==12: opt[8]=posmod(opt[8]+d,RESOLUTIONS.size())
            else: opt[9]=1-opt[9]
            apply_settings()
        return
    if mode=="title" and selected==0 and unlocked>0 and (tap(0) or pressed.has("Left")):
        arcade=true
        tour_score=0
        secret_pending=false
        chapter_continues=0
        load_stage(29)
        go("intro")
        return
    if not ok: return
    sound("tap")
    if mode=="bind":
        bind=true
        return
    if mode in ["title","pause"]: return_to=mode
    match rows[selected]:
        "ARCADE":
            arcade=true
            tour_score=0
            if unlocked>0:
                tour_score=mark
                stage=unlocked
                if secret_pending: go("secret_offer")
                else: match_start()
            else:
                load_stage(29)
                go("intro")
        "REMATCH": match_start()
        "STAGE SELECT":
            choosing_training=false
            go("select")
            selected=23
            load_stage(23)
        "TRAINING":
            arcade=false
            choosing_training=true
            go("select")
            selected=23
            load_stage(23)
        "MOVE LIST": go("moves")
        "OPTIONS": go("settings")
        "CREDITS": go("credits")
        "HIGH SCORES": go("scores")
        "RESUME": go("fight")
        "DUMMY": sim.dummy=(sim.dummy+1)%4
        "RESET": match_start(true)
        "EXIT": leave()
        "BACK": go(return_to)
        "KEYBOARD","GAMEPAD":
            pad_mode=selected==7
            go("bind")
        "DEFAULTS":
            opt=OPT.duplicate()
            keys=KEYS.duplicate()
            pad=PAD.duplicate()
            apply_settings()
        _: go("title")

func paint():
    if mode in ["gift","intro","dance"]: story()
    elif mode=="select": stage_select()
    elif mode in ["fight","ko","round"]:
        arena()
    elif mode=="versus": portraits()
    elif mode=="win": portraits(results)
    elif mode=="secret_offer":
        backdrop(95)
        rect(0,0,640,360,Color("08091bcf"))
        tag("SECRET CHALLENGER",62,4,HOT)
        say("GOVIND RAJ",320,145,4,GOLD)
        say("THE MIDNIGHT PHANTOM",320,195,2)
        say("START / ACCEPT    ESC / SKIP",320,285,2,ICE)
    elif mode=="title":
        title_art()
        rect(228,187,185,169,Color("0b081cdd"))
        if unlocked>0: say("LEFT / NEW RUN",123,337,1,GOLD)
        for i in MENU.size():
            var entry="CONTINUE %02d"%(unlocked+1) if i==0 and unlocked>0 else MENU[i]
            say(("> " if selected==i else "")+entry,320,191+i*20,2,GOLD if i==selected else MILK)
    else:
        backdrop(95)
        rect(0,0,640,360,Color("090817e9"))
        if mode=="continue":
            say("CONTINUE?",320,88,5)
            say(10-age/60,320,155,10,GOLD)
            say("START TO RETRY",320,292,2)
            return
        tag({"moves":"MOVE LIST","bind":"CONTROLS","result":"YOU WIN"}.get(mode,mode.to_upper()),21)
        var rows=options()
        if mode=="scores":
            rows=[]
            for i in scores.size(): rows.append("%02d   SHADOW    %07d"%[i+1,scores[i]])
            if rows.is_empty(): rows=["NO RECORDS"]
        if mode=="credits": rows=["SLOP FIGHTER","KERALA / CHRISTMAS EVE","ART AND CODE / CODEX","DIRECTION / SREEDEV M NAIR","MADE WITH ARTIFICIAL INTELLIGENCE","AND NATURAL STUPIDITY"]
        if mode=="moves": rows=GUIDE
        for i in rows.size():
            var label=rows[i]
            var active=selected==i and mode not in ["scores","credits","moves"]
            if mode=="settings" and i<6:
                label+="   "+(["EASY","ARCADE","HARD"][opt[i]] if i==0 else str(opt[i]))
            if mode=="settings" and i in [10,11]:
                label+="   "+("ON" if opt[i-4] else "OFF")
            if mode=="settings" and i==12:
                var res=RESOLUTIONS[opt[8]]
                label+="   "+str(res.x)+"X"+str(res.y)
            if mode=="settings" and i==13:
                label+="   "+("INTEGER" if opt[9] else "FIT")
            if mode=="bind":
                label+="   "+("PRESS KEY" if active and bind else str(pad[i] if pad_mode else keys[i]))
            if label=="DUMMY": label+="  "+["IDLE","HIGH","LOW","CPU"][sim.dummy]
            say(("> " if active else "")+label,320,69+i*(18 if mode in ["bind","settings"] else 21),2,GOLD if active else MILK)
        if mode in ["settings","bind"]: say("PAD / "+device.left(48),320,331,1,ICE)
        else: say("ENTER / CONFIRM      ESC / RETURN",320,333,1,ICE)

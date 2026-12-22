extends "res://Tour.gd"
const ACTIONS=["LEFT","RIGHT","JUMP","CROUCH","LP","MP","HP","LK","MK","HK","START","PAUSE","TRIPLE P","TRIPLE K"]
const KEYS=["A","D","W","S","J","K","L","U","I","O","Enter","Escape","Q","E"]
const PAD=["P14","P15","P12","P13","P2","P3","P10","P0","P1","RT","P6","P4","P9","LT"]
const MENU=["ARCADE","STAGE SELECT","TRAINING","MOVE LIST","OPTIONS","HIGH SCORES","CREDITS","EXIT"]
const SETTINGS=["DIFFICULTY","STICK ZONE","TRIGGER","RUMBLE","INPUT LOG","VOLUME","KEYBOARD","GAMEPAD","DISPLAY","REDUCED FLASH","SECRET SANTA","DEFAULTS","BACK"]
const OPT=[1,3,4,6,0,6,0,0,0,0,0,1]
# Preset indices are stored in existing profiles. Append new sizes only.
const RESOLUTIONS=[
    Vector2i(1280,720),Vector2i(640,480),Vector2i(800,600),Vector2i(1024,768),
    Vector2i(1280,800),Vector2i(1366,768),Vector2i(1600,900),Vector2i(1920,1080),
    Vector2i(1920,1200),Vector2i(2560,1080),Vector2i(2560,1440),Vector2i(3440,1440),
    Vector2i(3840,2160),Vector2i(2560,1600),Vector2i(1280,1024),Vector2i(5120,1440),
    Vector2i(640,360),Vector2i(1600,1000),Vector2i(1280,960),Vector2i(3840,1080),
    Vector2i(1600,1200),Vector2i(1600,1280),Vector2i(1680,720)
]
const RATIOS=["16:9","16:10","4:3","5:4","21:9","32:9"]
const PRESETS=[[16,0,5,6,7,10,12],[4,17,8,13],[1,2,3,18,20],[14,21],[22,9,11],[19,15]]
const DISPLAY_ROWS=["FULLSCREEN","ASPECT RATIO","RESOLUTION","PIXEL SCALE","TOUCH CONTROLS","BACK"]
var touch=preload("res://TouchControls.gd").new()
var touch_detected=false

func ratio_index():
    for i in PRESETS.size():
        if opt[8] in PRESETS[i]: return i
    return 0

func adjust_display(direction):
    var group=ratio_index()
    match selected:
        0: opt[7]=1-opt[7]
        1:
            var height=RESOLUTIONS[opt[8]].y
            var choices=PRESETS[posmod(group+direction,PRESETS.size())]
            opt[8]=choices[0]
            for id in choices:
                if abs(RESOLUTIONS[id].y-height)<abs(RESOLUTIONS[opt[8]].y-height):
                    opt[8]=id
        2:
            var sizes=PRESETS[group]
            opt[8]=sizes[posmod(sizes.find(opt[8])+direction,sizes.size())]
        3: opt[9]=1-opt[9]
        4: opt[10]=1-opt[10]
    apply_settings()

# Keep the game canvas intact, with extra space for native multi-touch controls.
var last_window_size=Vector2i.ZERO

func automatic_window():
    return OS.has_feature("web") or OS.has_feature("mobile")

func automatic_touch():
    return touch_detected or OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())

func _process(_delta):
    if get_window().size!=last_window_size: update_scale()

func draw_touch():
    touch.paint(self)

func _draw():
    paint()
    draw_touch()

# Grow the logical viewport on both axes instead of stretching the 640x360 fight.
func display_layout(screen_size:Vector2i, base:Vector2i, integer:bool) -> Vector2i:
    # Minimize and monitor changes can report a zero-sized client area.
    if screen_size.x<1 or screen_size.y<1: return base
    var factor=minf(float(screen_size.x)/base.x,float(screen_size.y)/base.y)
    if integer and factor>=1.0: factor=floorf(factor)
    factor=maxf(factor,0.001)
    return Vector2i(maxi(base.x,ceili(screen_size.x/factor)),maxi(base.y,ceili(screen_size.y/factor)))

func update_scale():
    var window=get_window()
    last_window_size=window.size
    if window.size.x<1 or window.size.y<1: return
    var active=bool(opt[10]) or automatic_touch()
    if touch.configure(active,window.size): sync_touch()
    var logical=display_layout(window.size,touch.size,bool(opt[9]))
    window.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
    # Fractional scaling fills odd resolutions; integer mode chooses an expanded
    # pixel grid, keeping pixels even except for unavoidable subpixel rounding.
    window.content_scale_stretch=Window.CONTENT_SCALE_STRETCH_FRACTIONAL
    if window.content_scale_size!=logical: window.content_scale_size=logical
    var aspect=float(maxi(1,window.size.x))/maxi(1,window.size.y)
    var actual=Vector2(logical)
    if actual.x/actual.y<aspect: actual.x=actual.y*aspect
    else: actual.y=actual.x/aspect
    position=((actual-Vector2(touch.size))*0.5).floor()+touch.offset
    view_bounds=Rect2(-position,actual)
    hud_bounds=Rect2(0,0,640,360) if touch.enabled else view_bounds
    queue_redraw()

func sync_touch():
    var actions=touch.active_actions()
    for i in ACTIONS.size():
        var code="T"+str(i)
        if i in actions:
            if code not in held:
                held.append(code)
                pressed.append(code)
        else: held.erase(code)

func reset_window():
    opt[7]=0
    opt[8]=16 # 640x360
    opt[9]=0
    applied_display=Vector3i(-1,-1,-1)

func _input(event):
    if OS.has_feature("windows") and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F11 and not bind:
        reset_window()
        apply_settings()
        return
    if event is InputEventScreenTouch or event is InputEventScreenDrag:
        if not touch.enabled:
            touch_detected=true
            update_scale()
            return
        var point=event.position-position
        var active=not (event is InputEventScreenTouch and (not event.pressed or event.canceled))
        touch.update(event.index,point,active)
        sync_touch()
        return
    if touch.enabled and not OS.has_feature("mobile"):
        if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
            touch.update(-1,event.position-position,event.pressed)
            sync_touch()
        elif event is InputEventMouseMotion and -1 in touch.fingers:
            touch.update(-1,event.position-position,true)
            sync_touch()
    super._input(event)

func _notification(what):
    super._notification(what)
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
        if touch!=null: touch.fingers.clear()
        pressed.clear()
    elif what==NOTIFICATION_WM_GO_BACK_REQUEST:
        if "Escape" not in pressed: pressed.append("Escape")

var applied_display=Vector3i(-1,-1,-1)
const GUIDE=["A D  WALK / HOLD AWAY TO GUARD","W  JUMP   S  CROUCH / LOW BLOCK","J K L  PUNCH    U I O  KICK","LP + LK  THROW","DOWN DF F + P  FROSTBOLT","F DOWN DF + P  UPPERCUT","DOWN DB B + K  FESTIVE SWEEP","HOLD B THEN F + P  SILENT NIGHT","TWO P OR K  EX SPECIAL / 40","QCF QCF + P OR 3P  SUPER / 100","SANTA / LAND ONE MOVE TO CLAIM","SHIELD -80 HIT / ECHO +55 HIT","RETURN / BLOCK TO SEND 70 BACK"]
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
const BALAYYA_STAGE=17
const BALAYYA_VICTORY=preload("res://audio/balayya_victory.mp3")
var victory_audio=AudioStreamPlayer.new()
var victory_frames=0

func boot():
    get_tree().quit_on_go_back=false
    add_child(victory_audio)
    victory_audio.stream=BALAYYA_VICTORY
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
    if OS.has_feature("windows"):
        if OS.get_cmdline_user_args().has("--safe-window") or Input.is_key_pressed(KEY_SHIFT):
            reset_window()
        elif not file.get_value("keys","window_migrated",false):
            # Avoid immediately restoring fullscreen from an earlier renderer.
            opt[7]=0
            opt[8]=0
            opt[9]=0
    # Older saves point to a fight ID, including retired supporting fights.
    if unlocked>0:
        unlocked=CAMPAIGN[mini(CAMPAIGN.bsearch(unlocked),CAMPAIGN.size()-1)]
        if unlocked==CAMPAIGN[0]: unlocked=0
    apply_settings()
    sim.reset()
    load_stage(23)
    # The web lobby passes an explicit mode as a Godot user argument.
    # Native launches without the argument keep the normal title screen.
    var launch_choice=""
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--lobby-mode="):
            launch_choice=arg.trim_prefix("--lobby-mode=")
            break
    if OS.has_feature("web") and launch_choice.is_empty():
        var browser_choice=JavaScriptBridge.eval("typeof window.slopLobbyMode === 'string' ? window.slopLobbyMode : ''",true)
        if browser_choice is String: launch_choice=browser_choice
    if not launch_choice.is_empty() and start_mode(launch_choice):
        print("Lobby mode: ",launch_choice)

func start_mode(choice:String) -> bool:
    if choice=="arcade":
        arcade=true
        choosing_training=false
        tour_score=0
        if unlocked>0:
            tour_score=mark
            stage=unlocked
            if secret_pending: go("secret_offer")
            else: match_start()
        else:
            load_stage(CAMPAIGN.back())
            go("intro")
        return true
    if choice in ["stage-select","training"]:
        arcade=false
        choosing_training=choice=="training"
        go("select")
        selected=0
        load_stage(CAMPAIGN[0])
        return true
    return false

func apply_settings():
    sim.difficulty=opt[0]
    if sim.gifts_on!=bool(opt[11]):
        sim.gifts_on=bool(opt[11])
        sim.reset_gifts()
    stick_zone=opt[1]*0.1
    trigger_zone=opt[2]*0.1
    show_log=bool(opt[4])
    reduced_flash=bool(opt[6])
    apply_display()
    var file=ConfigFile.new()
    if OS.has_feature("windows"): file.set_value("keys","window_migrated",true)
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
    opt[10]=clampi(int(opt[10]),0,1)
    if DisplayServer.get_name()=="headless": return
    if automatic_window():
        update_scale()
        return
    var desired=Vector3i(opt[7],opt[8],opt[9])
    if desired==applied_display:
        update_scale()
        return
    var window=get_window()
    window.min_size=Vector2i(320,180)
    if desired.x!=applied_display.x and (desired.x==1 or DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_WINDOWED):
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
    update_scale()

func down(i):
    return held.has(keys[i]) or held.has(pad[i]) or held.has("T"+str(i))
func tap(i):
    return pressed.has(keys[i]) or pressed.has(pad[i]) or pressed.has("T"+str(i))
func sound(id,vol=1.0):
    if opt[5]>0: play_audio(id,vol*opt[5]*0.1)
func go(dest):
    victory_audio.stop()
    victory_frames=0
    if dest=="win" and stage==BALAYYA_STAGE and results==1 and opt[5]>0:
        # Let the victory recording replace the normal stage music.
        for player in pool: player.stop()
        victory_audio.volume_db=linear_to_db(opt[5]*0.1)
        victory_audio.play()
        victory_frames=ceili(BALAYYA_VICTORY.get_length()*60)
    age=0
    selected=0
    bind=false
    mode=dest
func leave():
    victory_audio.stop()
    super.leave()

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
    if mode=="display": return DISPLAY_ROWS
    if mode=="settings": return SETTINGS
    if mode=="bind": return ACTIONS
    if mode=="result": return ["REMATCH","TITLE"]
    return title_options()
func title_options():
    return MENU.slice(0,7) if OS.has_feature("web") else MENU
func key_input():
    var raw=pressed[0]
    if raw=="Escape" or raw=="T11":
        bind=false
        return
    if raw.begins_with("T") and raw.substr(1).is_valid_int(): return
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
    if mode in ["title","versus","round","fight","win"] and victory_frames==0 and frame%period==0:
        var beat=frame/period
        if stage==23 and mode!="title":
            # Ikka's original kitchen rhythm: metallic clangs and a griddle beat.
            var melody=[0,0,3,5,7,5,3,0,7,7,10,7,5,3,2,0]
            sound("n"+str(melody[beat%16]),0.28)
            if beat%4 in [0,3]: sound("ikka_griddle",0.38)
            if beat%4==2: sound("ikka_clang",0.20)
            if beat%8==7: sound("ikka_sizzle",0.15)
        else:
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
        turn+=(int(tap(1) or pressed.has("Right"))-int(tap(0) or pressed.has("Left")))
        selected=posmod(selected+turn,SELECTABLE.size()+int(secret_unlocked))
        if turn: sound("tap")
        var target=SELECTABLE[selected] if selected<SELECTABLE.size() else 30
        if stage!=target: load_stage(target)
        if ok:
            arcade=false
            match_start(choosing_training)
        return
    if mode=="intro":
        if ok or age>=675:
            stage=CAMPAIGN[0]
            match_start()
        return
    if mode=="secret_offer":
        if ok:
            stage=30
            match_start()
        elif back or age>=600:
            secret_pending=false
            apply_settings()
            stage=26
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
        if sim.training and (pressed.has("Enter") or tap(10)):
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
            sound(cue,0.52 if cue.begins_with("ikka_") else 1.0)
            if cue in ["hit","heavy"] and opt[3]>0: rumble(opt[3]*0.09)
        sim.sounds.clear()
        if sim.winner>=0:
            if sim.winner<2: wins[sim.winner]+=1
            if stage==29 and sim.winner<2: wins[sim.winner]=2
            go("ko")
        return
    if mode=="versus":
        if age==1: sound("ikka_clang" if stage==23 else "n"+str(arena_id))
        if age>204 or ok: go("round")
        return
    if mode=="round":
        if age==1: sound(["round1","round2","final"][mini(round_no,3)-1])
        if age==58: sound("fight")
        if age>=89: go("fight")
        return
    if mode=="ko":
        if age==1 and sim.clock>0: sound("ko")
        if age==47 and sim.winner==1 and stage==23: sound("ikka_clang")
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
                            unlocked=26
                        else:
                            unlocked=0 if stage==CAMPAIGN.back() else CAMPAIGN[CAMPAIGN.find(stage)+1]
                            if stage==14: chapter_continues=0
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
        if age>=maxi(185,victory_frames) or ok or (victory_frames>0 and back):
            if results: go("continue")
            elif stage==CAMPAIGN.back() and arcade:
                load_stage(CAMPAIGN.back())
                go("gift")
            elif arcade and stage==23 and secret_pending:
                go("secret_offer")
            elif arcade and stage==30:
                stage=26
                match_start()
            elif arcade:
                stage=CAMPAIGN[CAMPAIGN.find(stage)+1]
                match_start()
            else: go("result")
        return
    if mode=="continue":
        if ok:
            if arcade and stage in [17,20,23]:
                chapter_continues+=1
                apply_settings()
            match_start()
        elif age>=600 or back:
            if arcade and stage==30:
                secret_pending=false
                apply_settings()
                stage=26
                match_start()
            else: go("title")
        elif age%60==0: sound("tap")
        return
    if mode in ["scores","moves","credits"]:
        if ok or back: go(return_to)
        return
    if mode=="display":
        if back or (ok and selected==5):
            go("settings")
            selected=SETTINGS.find("DISPLAY")
            return
        var visible_rows=[3,4,5] if automatic_window() else ([0,3,4,5] if opt[7] else [0,1,2,3,4,5])
        var move=int(tap(3) or pressed.has("Down"))-int(tap(2) or pressed.has("Up"))
        if move:
            selected=visible_rows[posmod(visible_rows.find(selected)+move,visible_rows.size())]
            sound("tap")
        var direction=int(tap(1) or pressed.has("Right") or ok)-int(tap(0) or pressed.has("Left"))
        if direction and selected in visible_rows and selected!=5: adjust_display(direction)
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
    if mode=="settings" and rows[selected]=="SECRET SANTA" and (ok or tap(0) or tap(1) or pressed.has("Right") or pressed.has("Left")):
        opt[11]=1-opt[11]
        apply_settings()
        return
    if mode=="settings" and rows[selected]=="REDUCED FLASH" and (ok or tap(0) or tap(1) or pressed.has("Right") or pressed.has("Left")):
        opt[6]=1-opt[6]
        apply_settings()
        return
    if mode=="title" and selected==0 and unlocked>0 and (tap(0) or pressed.has("Left")):
        arcade=true
        tour_score=0
        secret_pending=false
        chapter_continues=0
        load_stage(CAMPAIGN.back())
        go("intro")
        return
    if not ok: return
    sound("tap")
    if mode=="bind":
        bind=true
        return
    if mode in ["title","pause"]: return_to=mode
    match rows[selected]:
        "ARCADE": start_mode("arcade")
        "REMATCH": match_start()
        "STAGE SELECT": start_mode("stage-select")
        "TRAINING": start_mode("training")
        "MOVE LIST": go("moves")
        "OPTIONS": go("settings")
        "DISPLAY":
            go("display")
            if automatic_window(): selected=3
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
    elif mode=="display":
        backdrop(95)
        fill_view(Color("090817e9"))
        tag("DISPLAY",21)
        var size_now=get_window().size
        var res=RESOLUTIONS[opt[8]]
        var values=["ON" if opt[7] else "OFF",RATIOS[ratio_index()],"%dX%d"%[res.x,res.y],"INTEGER" if opt[9] else "FIT","ON" if opt[10] else "AUTO",""]
        if automatic_window(): values[0]="BROWSER" if OS.has_feature("web") else "NATIVE"
        if opt[7] or automatic_window():
            values[1]="AUTO"
            values[2]="NATIVE"
        for i in DISPLAY_ROWS.size():
            var color=GOLD if selected==i else MILK
            if (opt[7] and i in [1,2]) or (automatic_window() and i in [0,1,2]): color=Color("868aa4")
            var y=67+i*29
            say(DISPLAY_ROWS[i],125,y,2,color,0)
            if i!=5:
                var value=values[i]
                if selected==i: value="< "+value+" >"
                say(value,515,y,2,color,1)
            elif selected==i: say(">",105,y,2,GOLD)
        say("CURRENT   %dX%d"%[size_now.x,size_now.y],320,249,2,ICE)
        var hint="WINDOW PRESETS FIT YOUR DESKTOP. THE BACKGROUND EXPANDS."
        if opt[7]: hint="FULLSCREEN USES YOUR MONITOR. SWITCH OFF TO CHOOSE A WINDOW SIZE."
        if automatic_window(): hint="WINDOW SIZE IS MANAGED BY YOUR DEVICE OR BROWSER."
        if selected==4: hint="AUTO SHOWS CONTROLS ON TOUCH DEVICES. ON SHOWS THEM EVERYWHERE."
        if selected==3: hint="FIT FILLS SCREEN. INTEGER EXPANDS THE PIXEL GRID."
        if opt[9] and (size_now.x<touch.size.x or size_now.y<touch.size.y): hint="USING FIT UNTIL THE WINDOW CAN SHOW ALL PIXELS."
        say(hint,320,287,1,MILK)
        say("LEFT / RIGHT TO CHANGE     ESC TO RETURN",320,330,1,ICE)
    elif mode=="select": stage_select(choosing_training)
    elif mode in ["fight","ko","round"]:
        arena()
    elif mode=="versus": portraits()
    elif mode=="win": portraits(results)
    elif mode=="secret_offer":
        backdrop(95)
        fill_view(Color("08091bcf"))
        tag("SECRET CHALLENGER",62,4,HOT)
        say("GOVIND RAJ",320,145,4,GOLD)
        say("THE MIDNIGHT PHANTOM",320,195,2)
        say("START / ACCEPT    ESC / SKIP",320,285,2,ICE)
    elif mode=="title":
        title_art()
        rect(228,187,185,169,Color("0b081cdd"))
        if unlocked>0: say("LEFT / NEW RUN",123,337,1,GOLD)
        var menus=title_options()
        for i in menus.size():
            var entry="CONTINUE %02d"%(CAMPAIGN.find(unlocked)+1) if i==0 and unlocked>0 else menus[i]
            say(("> " if selected==i else "")+entry,320,191+i*20,2,GOLD if i==selected else MILK)
    else:
        backdrop(95)
        fill_view(Color("090817e9"))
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
            if mode=="settings" and label=="REDUCED FLASH":
                label+="   "+("ON" if opt[6] else "OFF")
            if mode=="bind":
                label+="   "+("PRESS KEY" if active and bind else str(pad[i] if pad_mode else keys[i]))
            if mode=="settings" and label=="SECRET SANTA":
                label+="   "+("ON" if opt[11] else "OFF")
            if label=="DUMMY": label+="  "+["IDLE","HIGH","LOW","CPU"][sim.dummy]
            say(("> " if active else "")+label,320,69+i*(18 if mode in ["bind","settings","moves"] else 21),2,GOLD if active else MILK)
        if mode in ["settings","bind"]: say("PAD / "+device.left(48),320,331,1,ICE)
        else: say("ENTER / CONFIRM      ESC / RETURN",320,333,1,ICE)

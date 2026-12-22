extends SceneTree
const Duel=preload("res://Duel.gd")
var pass_count=0
var failures=0
func check(ok,label):
    if not ok:
        printerr("FAIL ",label)
        failures+=1
        return
    pass_count+=1

func _initialize():
    run.call_deferred()

func run():
    var d=Duel.new()
    d.training=true
    for i in 18:
        d.reset()
        d.cpu.x=d.p.x+55
        if i>=12: d.p.y=19; d.p.vy=1.6
        var button=1<<(i%6)
        d.tick(0,-1 if i>=6 and i<12 else 0,false,button,button)
        check(d.p.move==i,"start "+str(i))
        for j in Duel.DATA[i][0]-1: d.tick(0,0,false,0,0)
        check(d.stats[0]>0,"active "+str(i))
    for dir in [-1,1]:
        for seq in [[2,3,6],[6,2,3],[2,1,4],[2,3,6,2,3,6]]:
            d.reset()
            d.p.face=dir
            d.p.meter=100
            for index in seq.size():
                var step=seq[index]
                var b=8 if seq[2]==4 else 1
                d.read_pad(((step-1)%3-1)*dir,(step-1)/3-1,b if index==seq.size()-1 else 0,b)
            check(d.pending==(23 if seq.size()>3 else {6:19,3:20,4:21}[seq[2]]),"motion "+str(seq))
    d.reset()
    for i in 36: d.read_pad(-1,0,0,0)
    d.read_pad(1,0,1,1)
    check(d.pending==22,"charge")
    d.reset()
    d.p.guard=true
    d.impact(d.cpu,d.p,0,120)
    check(d.p.block>0 and d.p.hp==1000,"guard")
    d.impact(d.cpu,d.p,11,100)
    check(d.p.hp<1000 and d.p.floor_time>0,"sweep")
    for i in 53+d.freeze: d.tick(0,0,false,0,0)
    check(d.p.floor_time==0,"wake")
    d.reset()
    d.cpu.x=d.p.x+64
    d.tick(1,1,true,0,0)
    for i in 55: d.tick(0,0,false,0,0)
    check(d.p.face==-1 and d.p.y==0,"crossup")
    d.training=false
    d.reset()
    d.clock=1
    d.cpu.hp=750
    d.tick(0,0,false,0,0)
    check(d.winner==0,"time")
    var game=load("res://Main.tscn").instantiate()
    game.profile="res://.unit_test.cfg"
    root.add_child(game)
    game.set_physics_process(false)
    game.keys=game.KEYS.duplicate()
    game.pad=game.PAD.duplicate()
    game.secret_unlocked=false
    game.secret_pending=false
    game.opt[5]=0
    game.unlocked=0
    game.pressed=["P6"]
    game.step()
    game.pressed=["P6"]
    game.step()
    game.pressed=[]
    check(game.mode=="versus","start")
    check(game.stage==3 and game.names[1]=="Dev Ji","Dev Ji first fight")
    check(game.intro=="Ath eppo parayan kazhiyila" and game.BANTER[3][0]==game.intro,"Dev Ji tagline")
    check(game.INTROS[28]=="Ammayi!! fish fry" and game.BANTER[28][0]==game.INTROS[28],"Rizz Khan tagline")
    check(game.reply=="#DEVJIKKOPPAM" and game.chars.has("#"),"Dev Ji defeat text and hashtag glyph")
    for i in 310: game.step()
    check(game.mode=="fight","announcements")
    for i in 2:
        game.sim.cpu.hp=0
        game.step()
        check(game.mode=="ko","KO")
        for j in 220: game.step()
    check(game.mode=="win" and game.wins==[2,0],"best of 3")
    check(game.results==0 and game.reply=="#DEVJIKKOPPAM","Dev Ji defeat message")
    check(game.CAMPAIGN[-2]==28 and game.ROSTER[28]=="Rizz Khan","Rizz Khan penultimate")
    for i in 5:
        seed(91+i)
        d.reset()
        for j in 9000:
            var dist=absf(d.p.x-d.cpu.x)
            var b=[1,2,32,4,8][j/14%5] if j%14==0 and dist<103 else 0
            if d.p.meter==100 and j%11==0: b=7
            d.tick(d.p.face if dist>76 else 0,0,false,b,b)
            if d.winner>=0: break
        check(d.winner!=-1,"AI completion")
        print("Bout ",i," winner ",d.winner," HP ",d.p.hp," / ",d.cpu.hp," frames ",d.elapsed)
    print("Testing match flow and all arena resources")
    game.arcade=false
    game.stage=23
    game.match_start()
    game.go("fight")
    game.wins=[0,1]
    game.sim.p.hp=0
    game.step()
    for j in 315: game.step()
    check(game.mode=="continue","continue prompt")
    game.pressed=["Enter"]
    game.step()
    game.pressed=[]
    check(game.mode=="versus" and game.wins==[0,0],"rematch")
    game.go("continue")
    for j in 600: game.step()
    check(game.mode=="title","expired continue")
    game.go("bind")
    game.bind=true
    game.selected=4
    game.pressed=["K"]
    game.step()
    check(game.keys[4]=="K" and game.keys[5]=="J","collision swap")
    game.pad_mode=true
    game.bind=true
    game.pressed=["P3"]
    game.step()
    check(game.pad[4]=="P3" and game.pad[5]=="P2","pad swap")
    game.match_start(true)
    game.pressed=["P3"]
    game.step()
    check(game.sim.p.move==0 and game.sim.training,"training pad")
    game.pressed=["Escape"]
    game.step()
    check(game.mode=="pause","pause")
    game.pressed=[]
    game.go("select")
    game.selected=0
    game.pressed=["Left"]
    game.step()
    check(game.stage==game.SELECTABLE.back(),"locked select wraps to final boss")
    game.secret_unlocked=true
    game.pressed=["Right"]
    game.step()
    check(game.stage==30,"secret select slot")
    game.pressed=[]
    for n in game.CAMPAIGN:
        game.load_stage(n)
        check(game.names[1]==game.ROSTER[n],"boss name "+str(n))
        check(game.sheets[1]!=null and game.street!=null,"resources "+str(n))
    game.sim.training=false
    game.mode="fight"
    game.sim.cinematic=0
    game.sim.transform_time=0
    for n in game.CAMPAIGN+[30]:
        game.load_stage(n)
        game.sim.elapsed=90
        var boss_banter=game.match_banter()
        check(boss_banter.size()==2 and boss_banter[0]==game.ROSTER[n],"boss banter "+str(n))
        game.sim.elapsed=450
        var shadow_banter=game.match_banter()
        check(shadow_banter.size()==2 and shadow_banter[0]==game.names[0],"Shadow response "+str(n))
        game.sim.elapsed=280
        check(game.match_banter().is_empty(),"banter expires "+str(n))
    game.sim.training=true
    game.sim.elapsed=90
    check(game.match_banter().is_empty(),"no training banter")
    game.sim.training=false
    for pair in [[3,"dev_ji"],[28,"rizz_khan"],[5,"selmon_bhai"],[8,"barroz_pappa"],[11,"vijay_na"],[14,"putturumees"],[17,"balayya_garu"],[20,"odiyan"],[26,"sampoornesh_babu"],[30,"govind_raj"]]:
        game.load_stage(pair[0])
        check(game.sheets[1].resource_path=="res://art/"+pair[1]+".png","new boss art "+pair[1])
        check(game.sheets[1].get_size()==Vector2(1040,512),"runtime atlas "+pair[1])
        check(game.street!=null,"arena "+pair[1])
    # Rasheed's food moves retain their original frame data and blockability.
    d.stage=23
    for pair in [[d.BOLT,"porotta"],[d.BARRAGE,"beef"],[d.RIZZ,"combo"]]:
        d.reset()
        check(d.begin(d.cpu,pair[0]),"Ikka move startup "+pair[1])
        for i in d.DATA[pair[0]][0]: d.advance(d.cpu)
        check(d.shots.size()==1 and d.shots[0].food==pair[1],"Ikka food projectile "+pair[1])
        check(d.shots[0].power==d.DATA[pair[0]][3],"unchanged projectile power "+pair[1])
    d.reset()
    d.cpu.meter=100
    check(d.begin(d.cpu,d.SUPER),"Ikka feast super startup")
    for i in d.DATA[d.SUPER][0]+d.DATA[d.SUPER][1]: d.advance(d.cpu)
    check(d.shots.size()==7,"Ikka feast seven shots")
    check(d.shots.map(func(s): return s.food)==["porotta","beef","porotta","beef","porotta","beef","porotta"],"alternating food volley")
    d.reset()
    d.projectile(d.p,d.BOLT,67,4.7,80)
    check(d.shots[0].food.is_empty(),"player projectile unaffected")
    d.reset()
    d.cpu.move=d.COUNTER
    d.cpu.age=3
    d.impact(d.p,d.cpu,d.LP,38)
    check(d.p.hp<1000 and "ikka_clang" in d.sounds and d.fx[0][4],"Ikka porotta counter")
    d.stage=28
    d.reset()
    d.projectile(d.cpu,d.RIZZ,67,4.7,90)
    check(d.shots[0].food.is_empty() and "love" in d.sounds,"other boss projectile unaffected")
    game.load_stage(23)
    check(game.super_name=="UNLIMITED POROTTA AND BEEF" and game.STAGES[23].contains("POROTTA"),"Ikka themed super and stage")
    for cue in ["ikka_flip","ikka_clang","ikka_sizzle","ikka_griddle"]:
        check(ResourceLoader.exists("res://audio/"+cue+".wav"),"Ikka audio "+cue)
    d.stage=20
    d.reset()
    d.cpu.meter=100
    check(d.begin(d.cpu,d.STEP),"ghost step startup")
    var old_x=d.cpu.x
    for i in 14: d.advance(d.cpu)
    check(absf(d.cpu.x-old_x)>100,"ghost step displacement")
    d.reset()
    d.cpu.meter=80
    check(d.begin(d.cpu,d.STANCE),"stance startup")
    for i in 23: d.advance(d.cpu)
    check(d.cpu.stance>0 and d.cpu.meter<80,"stance cost and duration")
    d.reset()
    check(d.begin(d.cpu,d.SLAM),"slam startup")
    for i in 18: d.advance(d.cpu)
    check(d.shots.size()==1 and d.shots[0].y==20,"ground shockwave")
    game.load_stage(29)
    check(game.names[1]=="Pe10" and game.sheets[1].resource_path=="res://art/pe10.png","Pe10 finale")
    check(29 not in game.SELECTABLE and game.CAMPAIGN.back()==29,"Arcade exclusive finale")
    d.stage=29
    d.reset()
    d.cpu.hp=0
    d.tick(0,0,false,0,0)
    check(d.form==1 and d.cpu.hp==1000 and d.winner==-1,"Pe10 phase two")
    d.transform_time=0
    d.cpu.hp=0
    d.tick(0,0,false,0,0)
    check(d.form==2 and d.cpu.hp==1000 and d.winner==-1,"Pe10 phase three")
    game.arcade=true
    game.stage=23
    game.secret_pending=true
    game.results=0
    game.go("win")
    game.age=185
    game.step()
    check(game.mode=="secret_offer","secret offer")
    game.pressed=["Enter"]
    game.step()
    check(game.stage==30 and game.mode=="versus","secret entry")
    game.pressed=[]
    game.results=0
    game.go("win")
    game.age=185
    game.step()
    check(game.stage==26 and game.mode=="versus","secret campaign return")
    game.opt=game.OPT.duplicate()
    game.go("settings")
    game.selected=game.SETTINGS.find("DISPLAY")
    game.pressed=["Enter"]
    game.step()
    check(game.mode=="display","open display settings")
    game.pressed=["Down"]
    game.step()
    game.pressed=["Right"]
    game.step()
    check(game.RESOLUTIONS[game.opt[8]]==Vector2i(1280,800),"change aspect ratio")
    game.selected=2
    game.step()
    check(game.RESOLUTIONS[game.opt[8]]==Vector2i(1600,1000),"cycle within 16:10")
    game.selected=3
    game.step()
    var saved=ConfigFile.new()
    check(saved.load(game.profile)==OK and saved.get_value("keys","settings").slice(7,10)==[0,17,1],"save display settings")
    game.selected=0
    game.step()
    game.pressed=["Down"]
    game.step()
    check(game.opt[7]==1 and game.selected==3,"skip native fullscreen size")
    game.pressed=["Escape"]
    game.step()
    check(game.mode=="settings" and game.SETTINGS[game.selected]=="DISPLAY","back to display row")
    game.selected=game.SETTINGS.find("DEFAULTS")
    game.pressed=["Enter"]
    game.step()
    check(game.opt==game.OPT,"restore display defaults")
    game.arcade=false
    game.pressed=[]
    game.stage=game.BALAYYA_STAGE
    game.match_start()
    game.wins=[0,1]
    game.sim.winner=1
    game.go("ko")
    game.age=121
    game.step()
    check(game.mode=="round" and game.victory_frames==0 and not game.victory_audio.playing,"Balayya round win is silent")
    game.wins=[0,2]
    game.sim.winner=1
    game.go("ko")
    game.age=121
    game.step()
    check(game.mode=="win" and game.results==1 and game.victory_audio.playing,"Balayya match victory plays clip")
    check(game.victory_frames>=800,"full victory recording")
    check(is_equal_approx(game.victory_audio.volume_db,linear_to_db(game.opt[5]*0.1)),"victory respects volume")
    game.age=185
    game.step()
    check(game.mode=="win","victory stays until the clip finishes")
    game.age=game.victory_frames-1
    game.step()
    check(game.mode=="continue" and not game.victory_audio.playing,"clip ends before continue")
    game.go("win")
    game.pressed=["Enter"]
    game.step()
    check(game.mode=="continue" and not game.victory_audio.playing,"skip stops victory audio")
    game.opt[5]=0
    game.go("win")
    check(game.victory_frames==0 and not game.victory_audio.playing,"muted victory")
    game.opt[5]=6
    game.results=0
    game.go("win")
    check(game.victory_frames==0 and not game.victory_audio.playing,"player victory has no clip")
    game.results=1
    game.load_stage(5)
    game.go("win")
    check(game.victory_frames==0 and not game.victory_audio.playing,"other boss victory has no clip")
    for resolution in [Vector2i(1280,720),Vector2i(1920,1200),Vector2i(1024,768),Vector2i(1280,1024),Vector2i(2560,1080),Vector2i(5120,1440),Vector2i(390,844),Vector2i(853,481)]:
        for integer in [false,true]:
            var base=Vector2i(640,360)
            var dimensions=game.display_layout(resolution,base,integer)
            check(dimensions.x>=640 and dimensions.y>=360,"full frame "+str(resolution))
            var aspect=float(resolution.x)/resolution.y
            var error=absf(float(dimensions.x)/dimensions.y-aspect)
            check(error<0.012,"aspect preserved "+str(resolution))
    for minimized in [Vector2i(0,1080),Vector2i(1920,0),Vector2i.ZERO]:
        check(game.display_layout(minimized,Vector2i(640,360),false)==Vector2i(640,360),"ignore minimized viewport")
    check(game.display_layout(Vector2i(1920,1200),Vector2i(640,360),false)==Vector2i(640,400),"16:10 adds vertical space")
    check(game.display_layout(Vector2i(2560,1080),Vector2i(640,360),false)==Vector2i(854,360),"21:9 reveals lateral scenery")
    game.opt[10]=1
    game.update_scale()
    check(game.touch.enabled,"forced touch controls")
    var tc=game.touch
    tc.configure(false,Vector2i(1920,1080))
    tc.configure(true,Vector2i(1600,900))
    check(tc.size==Vector2i(640,480) and tc.offset==Vector2.ZERO,"bottom touch panel")
    tc.update(0,Vector2(20,458),true)
    tc.update(1,Vector2(399,389),true)
    game.sync_touch()
    check(game.down(0) and game.down(3) and game.down(4),"touch diagonal and simultaneous punch")
    tc.update(0,Vector2.ZERO,false)
    game.sync_touch()
    check(not game.down(0) and not game.down(3) and game.down(4),"independent finger release")
    tc.update(1,Vector2.ZERO,false)
    tc.configure(true,Vector2i(2400,1080))
    check(tc.size==Vector2i(880,360) and tc.offset==Vector2(120,0),"ultrawide side rails")
    tc.update(2,Vector2(-95,250),true)
    tc.update(3,Vector2(672,260),true)
    game.sync_touch()
    check(game.down(10) and game.down(12),"touch confirm and triple punch")
    tc.fingers.clear()
    game.sync_touch()
    check(not game.down(10) and not game.down(12),"touch inputs clear")
    # Browser lobby mode routes use the same game transitions as native menus.
    game.unlocked=0
    check(game.start_mode("arcade") and game.mode=="intro" and game.arcade,"lobby arcade new campaign")
    game.unlocked=8
    game.mark=1234
    game.secret_pending=false
    check(game.start_mode("arcade") and game.mode=="versus" and game.stage==8 and game.tour_score==1234,"lobby arcade resumes")
    check(game.start_mode("stage-select") and game.mode=="select" and not game.choosing_training and not game.arcade,"lobby stage select")
    game.pressed=["Enter"]
    game.step()
    check(game.mode=="versus" and not game.sim.training and game.unlocked==8,"lobby stage select normal fight preserves progress")
    check(game.start_mode("training") and game.mode=="select" and game.choosing_training,"lobby training selection")
    game.pressed=["Enter"]
    game.step()
    check(game.mode=="fight" and game.sim.training and game.unlocked==8,"lobby training fight preserves progress")
    check(not game.start_mode("unknown"),"lobby rejects unknown mode")
    var santa=Duel.new()
    santa.gift_rng.seed=120
    santa.reset()
    var seen=[]
    for i in 8:
        santa.deal()
        check(not seen.has(santa.previous_pair),"unique deal "+str(i))
        seen.append(santa.previous_pair)
        check(santa.rewards[0]!=santa.rewards[1] and not santa.rewards.has(0),"different gifts and skip full HP")
    santa.reset()
    santa.training=true
    for i in 600: santa.gift_tick()
    check(santa.offer.is_empty(),"training stays gift-free")
    santa.training=false
    santa.gifts_on=false
    for i in 600: santa.gift_tick()
    check(santa.offer.is_empty(),"classic fights stay gift-free")
    santa.gifts_on=true
    santa.deal()
    santa.freeze=2
    santa.tick(0,0,false,0,0)
    check(santa.gift_time==420,"hit pause freezes gift timer")
    for i in 420: santa.gift_tick()
    check(santa.offer.is_empty() and santa.score==0 and santa.p.hp==1000,"expiry has no penalty")
    santa.reset()
    santa.offer=[0,1]
    santa.rewards=[2,1]
    santa.gift_time=90
    santa.cpu.guard=true
    santa.impact(santa.p,santa.cpu,0,38)
    check(santa.gift_time==90,"guarded punch cannot claim")
    santa.cpu.guard=false
    santa.cpu.block=0
    santa.impact(santa.p,santa.cpu,0,38)
    check(santa.charm==2 and santa.deliveries==1 and santa.score==880,"one shield and bonus")
    santa.impact(santa.cpu,santa.p,0,38)
    check(santa.p.hp==1000 and santa.charm==-1,"shield consumed once")
    santa.reset()
    santa.charm=3
    santa.impact(santa.p,santa.cpu,0,38)
    check(santa.cpu.hp==907 and santa.charm==-1,"echo damage")
    santa.reset()
    santa.p.guard=true
    santa.offer=[2,1]
    santa.rewards=[4,0]
    santa.gift_time=120
    santa.impact(santa.cpu,santa.p,0,38)
    check(santa.charm==4 and santa.cpu.hp==1000,"return arms after block")
    santa.cpu.hp=40
    santa.impact(santa.cpu,santa.p,0,38)
    check(santa.cpu.hp==1 and santa.charm==-1,"return cannot KO")
    santa.reset()
    santa.p.hp=970
    santa.p.meter=90
    santa.offer=[0,1]
    santa.rewards=[1,0]
    santa.claim(3,false)
    check(santa.p.hp==1000 and santa.p.meter==90,"kick selects second gift and caps HP")
    santa.offer=[0,1]
    santa.claim(0,false)
    check(santa.p.meter==100,"aura capped")
    santa.reset()
    check(santa.charm==-1 and santa.offer.is_empty() and santa.deliveries==0,"new round clears gifts")
    game.free()
    print(pass_count," checks passed")
    await create_timer(0.3).timeout
    quit(int(failures>0))

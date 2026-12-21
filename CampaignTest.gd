extends SceneTree
func _initialize():
    play.call_deferred()
func play():
    seed(2305)
    var g=load("res://Main.tscn").instantiate()
    g.profile="res://.campaign_test.cfg"
    root.add_child(g)
    g.set_physics_process(false)
    g.sim.gift_rng.seed=120
    g.unlocked=0
    g.secret_unlocked=false
    g.secret_pending=false
    g.chapter_continues=0
    g.opt[0]=1 if OS.get_cmdline_user_args().has("arcade") else 0
    g.opt[5]=0
    g.apply_settings()
    var retries=0
    var stage=-1
    var transitions={}
    var champs={}
    var modes={}
    for i in 600000:
        var keys=[]
        modes[g.mode]=true
        if g.mode=="fight":
            var d=g.sim
            if g.stage!=stage:
                stage=g.stage
                print("TRIAL ","SECRET" if stage==30 else g.CAMPAIGN.find(stage)+1," ",g.names[1])
            if g.stage==29: transitions[d.form]=true
            var dx=d.cpu.x-d.p.x
            if absf(dx)>73: keys.append("D" if dx>0 else "A")
            if d.p.meter>=100 and i%4==0:
                keys.append_array(["J","K","L"])
            elif absf(dx)<99 and i%6==0:
                keys.append(["J","K","L","O","I"][i/6%5])
            elif d.cpu.move>=0 and d.cpu.age<7 and d.p.move<0:
                keys=["A" if dx>0 else "D"]
        elif g.mode=="win" and g.results==0:
            if g.stage<30: champs[g.stage]=true
            keys=["Enter"]
        elif g.mode=="secret_offer":
            if i%2==0: keys=["Enter"] if OS.get_cmdline_user_args().has("secret") else ["Escape"]
        elif g.mode=="continue":
            retries+=1
            keys=["Enter"]
        elif g.mode in ["title","intro","versus"] or (g.mode=="gift" and g.age>120) or (g.mode=="dance" and g.age>130):
            if i%2==0: keys=["Enter"]
        elif g.mode=="credits": break
        g.pressed=[]
        for key in keys:
            if key not in g.held: g.pressed.append(key)
        g.held=keys
        g.step()
    print("WON ",champs.size()," / ",g.CAMPAIGN.size(),"   retries ",retries,"   forms ",transitions.keys(),"   modes ",modes.keys()," end ",g.mode)
    var success=champs.size()==g.CAMPAIGN.size() and transitions.size()==3 and g.mode=="credits"
    if OS.get_cmdline_user_args().has("secret"):
        success=success and g.secret_unlocked
        print("SECRET BOSS UNLOCKED ",g.secret_unlocked)
    g.free()
    await create_timer(0.25).timeout
    quit(0 if success else 1)

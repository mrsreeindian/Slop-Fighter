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
    for i in 310: game.step()
    check(game.mode=="fight","announcements")
    for i in 2:
        game.sim.cpu.hp=0
        game.step()
        check(game.mode=="ko","KO")
        for j in 220: game.step()
    check(game.mode=="win" and game.wins==[2,0],"best of 3")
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
    game.selected=23
    game.pressed=["Right"]
    game.step()
    check(game.stage==3,"stage page")
    game.pressed=[]
    for n in 30:
        game.load_stage(n)
        check((game.sheets[1].resource_path=="res://art/sahur.png")==(n==2),"Sahur exclusive to Match 3")
        check((game.sheets[1].resource_path=="res://art/chaya.png")==(n==22),"Chayakada Guy exclusive to Match 23")
        if n==22:
            check(game.names[1]=="CHAYAKADA GUY" and game.super_name=="METRE CHAYA" and game.enemy_color==Color.WHITE,"tea vendor presentation")
        if n==23:
            check(game.names[1]=="RASHEED IKKA" and game.sheets[1].resource_path=="res://art/ikka.png" and game.super_name=="UNLIMITED POROTTA WORKS","Ikka restored after tea shop")
        check(game.sheets[1]!=null and game.street!=null,"resources "+str(n))
    for pair in [[5,"selmon_bhai"],[8,"barroz_pappa"],[11,"vijay_na"],[14,"putturumees"],[17,"balayya_garu"],[20,"odiyan"],[26,"sampoornesh_babu"],[30,"govind_raj"]]:
        game.load_stage(pair[0])
        check(game.sheets[1].resource_path=="res://art/"+pair[1]+".png","new boss art "+pair[1])
        check(game.sheets[1].get_size()==Vector2(1040,512),"runtime atlas "+pair[1])
        check(game.street!=null,"arena "+pair[1])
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
    d.stage=29
    d.reset()
    d.cpu.hp=0
    d.tick(0,0,false,0,0)
    check(d.form==1 and d.cpu.hp==1000 and d.winner==-1,"Santa phase two")
    d.transform_time=0
    d.cpu.hp=0
    d.tick(0,0,false,0,0)
    check(d.form==2 and d.cpu.hp==1000 and d.winner==-1,"Santa phase three")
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
    check(game.stage==24 and game.mode=="versus","secret campaign return")
    game.free()
    print(pass_count," checks passed")
    await create_timer(0.3).timeout
    quit(int(failures>0))

extends SceneTree

func _initialize():
    capture.call_deferred()

func shot(game,label):
    game.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    if img and not img.is_empty():
        var err=img.save_png("res://screenshots/"+label+".png")
        print("SHOT ",label," ",err)
    else:
        printerr("Screenshot unavailable ",label)

func capture():
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))
    var game=load("res://Main.tscn").instantiate()
    game.profile="res://.screenshot_test.cfg"
    root.add_child(game)
    game.set_physics_process(false)
    game.opt[5]=0
    await shot(game,"00_title")
    for n in game.CAMPAIGN+[30]:
        game.stage=n
        game.match_start()
        game.go("fight")
        game.sim.cpu.x=game.sim.p.x+127
        game.cam=95
        game.sim.elapsed=90
        await shot(game,"%02d_%s"%[game.ROSTER.keys().find(n)+1,game.names[1].to_lower().replace(" ","_")])
        if n==3:
            game.results=0
            game.go("win")
            await shot(game,"01_dev_ji_defeat")
        if n==23:
            game.sim.deal()
            game.sim.offer=[1,2]
            game.sim.rewards=[1,4]
            await shot(game,"secret_santa")
            game.sim.reset_gifts()
            game.go("versus")
            await shot(game,"08_ikka_entrance")
            game.go("fight")
            game.sim.projectile(game.sim.cpu,game.sim.BOLT,66,4.7,80)
            game.sim.shots[-1].x-=75
            game.sim.projectile(game.sim.cpu,game.sim.BARRAGE,95,5.6,42)
            game.sim.shots[-1].x-=140
            game.sim.projectile(game.sim.cpu,game.sim.RIZZ,50,4.7,90)
            game.sim.shots[-1].x-=195
            await shot(game,"08_ikka_food_barrage")
            game.sim.shots.clear()
            game.sim.cinematic=28
            game.sim.director=1
            await shot(game,"08_ikka_super")
            game.sim.cinematic=0
            game.results=1
            game.go("win")
            await shot(game,"08_ikka_victory")
        if n==29:
            for phase in [1,2]:
                game.sim.form=phase
                game.form_change()
                await shot(game,"11_pe10_phase_"+str(phase+1))
    game.load_stage(23)
    game.stage=23
    game.match_start()
    game.go("fight")
    game.sim.cpu.x=game.sim.p.x+127
    game.cam=95
    game.sim.elapsed=90
    game.opt[9]=0
    for size in [Vector2i(960,540),Vector2i(960,600),Vector2i(800,600),Vector2i(960,408),Vector2i(1152,324),Vector2i(420,720)]:
        root.size=size
        await process_frame
        await process_frame
        game.update_scale()
        print("LAYOUT ",size," visible ",root.get_visible_rect()," bounds ",game.view_bounds," offset ",game.position)
        await shot(game,"layout_%dx%d"%[size.x,size.y])
    game.opt[9]=1
    root.size=Vector2i(955,575)
    await process_frame
    game.update_scale()
    await shot(game,"layout_integer_955x575")
    game.opt[9]=0
    game.opt[10]=1
    root.size=Vector2i(960,408)
    await process_frame
    game.update_scale()
    await shot(game,"layout_touch_960x408")
    game.free()
    quit()

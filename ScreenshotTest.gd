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
        await shot(game,"%02d_%s"%[game.ROSTER.keys().find(n)+1,game.names[1].to_lower().replace(" ","_")])
        if n==29:
            for phase in [1,2]:
                game.sim.form=phase
                game.form_change()
                await shot(game,"09_pe10_phase_"+str(phase+1))
    game.free()
    quit()

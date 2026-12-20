extends RefCounted
# All hit targets use the same local coordinates as the arcade cabinet.
var size=Vector2i(640,360)
var offset=Vector2.ZERO
var buttons=[]
var fingers={}
var enabled=false
var wide=false

func configure(active, screen_size):
    var use_rails=active and screen_size.x>=screen_size.y*2.0
    if active==enabled and use_rails==wide: return false
    enabled=active
    wide=use_rails
    buttons.clear()
    fingers.clear()
    size=Vector2i(880,360) if wide else (Vector2i(640,480) if active else Vector2i(640,360))
    offset=Vector2(120,0) if wide else Vector2.ZERO
    if not active: return true
    if wide:
        add_dpad(Vector2(-114,112),36)
        add_button(10,"START",Rect2(-114,234,108,46))
        add_button(11,"BACK",Rect2(-114,292,108,46))
        for row in 3:
            add_button(4+row,["LP","MP","HP"][row],Rect2(646,63+row*57,52,49))
            add_button(7+row,["LK","MK","HK"][row],Rect2(702,63+row*57,52,49))
        add_button(12,"3P",Rect2(646,244,52,49))
        add_button(13,"3K",Rect2(702,244,52,49))
    else:
        add_dpad(Vector2(10,364),37)
        add_button(10,"START",Rect2(138,369,92,48))
        add_button(11,"BACK",Rect2(138,423,92,48))
        add_button(12,"3P",Rect2(256,369,80,48))
        add_button(13,"3K",Rect2(256,423,80,48))
        for col in 3:
            add_button(4+col,["LP","MP","HP"][col],Rect2(368+col*87,369,80,48))
            add_button(7+col,["LK","MK","HK"][col],Rect2(368+col*87,423,80,48))
    return true

func add_button(action,label,bounds):
    buttons.append({"actions":[action],"label":label,"rect":bounds})

func add_dpad(origin,cell):
    for y in 3:
        for x in 3:
            var actions=[]
            if x!=1: actions.append(0 if x==0 else 1)
            if y!=1: actions.append(2 if y==0 else 3)
            if actions.is_empty(): continue
            var label=[["UL","UP","UR"],["<","",">"],["DL","DN","DR"]][y][x]
            buttons.append({"actions":actions,"label":label,"rect":Rect2(origin+Vector2(x,y)*cell,Vector2.ONE*cell)})

func actions_at(point):
    for button in buttons:
        if button.rect.has_point(point): return button.actions
    return []

func update(id,point,down):
    if down: fingers[id]=actions_at(point)
    else: fingers.erase(id)

func active_actions():
    var actions=[]
    for list in fingers.values():
        for action in list:
            if action not in actions: actions.append(action)
    return actions

func paint(game):
    if not enabled: return
    if wide:
        game.rect(-120,0,120,360,Color("100e21"))
        game.rect(640,0,120,360,Color("100e21"))
        game.say("MOVE",-60,87,1,game.ICE)
        game.say("ATTACK",700,42,1,game.ICE)
    else:
        game.rect(0,360,640,120,Color("100e21"))
    var active=active_actions()
    for button in buttons:
        var box=button.rect.grow(-2)
        var pressed_now=false
        for action in button.actions:
            if action in active: pressed_now=true
        var outline=game.GOLD if pressed_now else Color("535771")
        game.draw_rect(box,Color("5b362b") if pressed_now else Color("232744"))
        game.draw_rect(box,outline,false,2)
        var text=button.label
        if text=="BACK" and game.mode=="fight": text="PAUSE"
        game.say(text,box.get_center().x,box.get_center().y-7,2,game.GOLD if pressed_now else game.MILK)

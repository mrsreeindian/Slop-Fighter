extends Node2D

var held = []
var pressed = []
var device = "Offline"
var stick_zone = 0.3
var trigger_zone = 0.4
var pool = []
var cache = {}


var closing=false

func _ready():
    get_tree().auto_accept_quit=false
    for i in range(18):
        var player = AudioStreamPlayer.new()
        add_child(player)
        pool.append(player)
    boot()

func boot():
    pass

func step():
    pass

func paint():
    pass

func _input(event):
    if event is InputEventKey and not event.echo:
        var code = OS.get_keycode_string(event.keycode)
        if event.pressed and not held.has(code):
            held.append(code)
            pressed.append(code)
        elif not event.pressed:
            held.erase(code)
func _notification(what):
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        leave()
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
        held.clear()

func _physics_process(_delta):
    var ids = Input.get_connected_joypads()
    var buttons = []
    device = "Offline"
    if ids.size()>0:
        var j = ids[0]
        device = Input.get_joy_name(j)
        for i in range(21):
            if Input.is_joy_button_pressed(j,i):
                buttons.append("P"+str(i))
        for i in range(2):
            var value = Input.get_joy_axis(j,i)
            if abs(value)>stick_zone:
                buttons.append([["P14","P15"],["P12","P13"]][i][int(value>0)])
            if Input.get_joy_axis(j,i+4)>trigger_zone:
                buttons.append(["LT","RT"][i])
    for code in held.duplicate():
        if (code.begins_with("P") and code.length()>1 and code.substr(1).is_valid_int()) or code in ["LT","RT"]:
            if not buttons.has(code):
                held.erase(code)
    for code in buttons:
        if not held.has(code):
            pressed.append(code)
            held.append(code)
    step()
    pressed.clear()
    queue_redraw()

func _draw():
    paint()

func rumble(amount):
    for id in Input.get_connected_joypads():
        Input.start_joy_vibration(id,amount,amount,0.1)

func leave():
    if closing: return
    closing=true
    set_physics_process(false)
    for player in pool:
        player.stop()
        player.stream=null
    cache.clear()
    await get_tree().create_timer(0.2).timeout
    get_tree().quit()

func play_audio(id,volume):
    if not cache.has(id):
        cache[id] = load("res://audio/"+id+".wav")
    var player = pool.pop_front()
    pool.append(player)
    player.stream = cache[id]
    player.volume_db = linear_to_db(volume)
    player.play()



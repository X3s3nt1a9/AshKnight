extends Node2D
# Главная сцена: уровни (1-1, 1-2, ...), переходы между комнатами, ввод с экрана
const Dungeon = preload("res://scripts/dungeon.gd")
const ROOM = preload("res://scenes/room.tscn")
const PLAYER = preload("res://scenes/player.tscn")
const HUD = preload("res://scenes/hud.tscn")
const MENU = preload("res://scenes/menu.tscn")
const PERKS = preload("res://scenes/perks.tscn")
const T = 48
const VERSION = "0.1.4.1"
const MAX_LEVEL = 12
const BG = [Color("#0d0a12"), Color("#08111a"), Color("#140a08"), Color("#08120c")]
var level = 1
var dungeon = {}
var cell = Vector2i.ZERO
var room = null
var player = null
var state = "play"
var msg = ""
var msg_t = 0.0
var touch = false
var joy_id = -1
var joy_o = Vector2.ZERO
var joy_v = Vector2.ZERO
var atk_id = -1
var dash_req = false
var swap_req = false
var interact_req = false
var offer_text = ""
var shake = 0.0
var cam
var layer
var pause_menu = null

func _ready() -> void:
    touch = DisplayServer.is_touchscreen_available()
    cam = $Camera
    layer = $Layer
    player = $Player
    player.game = self
    $Layer/Hud.game = self
    new_game()

func world() -> int:
    return int((level - 1) / 3) + 1

func label() -> String:
    return "%d-%d" % [int((level - 1) / 3) + 1, (level - 1) % 3 + 1]

# портал: на уровнях x-1 сначала выбор усиления, на остальных сразу дальше
func portal_used() -> void:
    if level >= MAX_LEVEL:
        state = "won"
        return
    if (level - 1) % 3 != 1:
        var pool = []
        for k in Ctl.PERKS:
            if not player.has_perk(k):
                pool.append(k)
        if not pool.is_empty():
            pool.shuffle()
            state = "perk"
            get_tree().paused = true
            var m = PERKS.instantiate()
            m.game = self
            m.ids = pool.slice(0, 3)
            layer.add_child(m)
            return
    next_level()

func pick_perk(id: String) -> void:
    player.perks.append(id)
    for c in layer.get_children():
        if c.has_method("_ready") and c.get("ids") != null:
            c.queue_free()
    get_tree().paused = false
    state = "play"
    next_level()
    say("Усиление: " + Ctl.PERKS[id][0])

func pause_game() -> void:
    state = "pause"
    get_tree().paused = true
    pause_menu = MENU.instantiate()
    pause_menu.mode = "pause"
    pause_menu.game = self
    layer.add_child(pause_menu)

func resume() -> void:
    if pause_menu != null:
        pause_menu.queue_free()
        pause_menu = null
    get_tree().paused = false
    state = "play"

# микро-пауза при попадании (хит-стоп)
func hitstop(sec: float) -> void:
    Engine.time_scale = 0.05
    await get_tree().create_timer(sec, true, false, true).timeout
    Engine.time_scale = 1.0

func _exit_tree() -> void:
    Engine.time_scale = 1.0

func say(t: String) -> void:
    msg = t
    msg_t = 2.6

func new_game() -> void:
    get_tree().paused = false
    Engine.time_scale = 1.0
    level = 1
    player.reset()
    state = "play"
    start_level()

func start_level() -> void:
    dungeon = Dungeon.generate(level)
    RenderingServer.set_default_clear_color(BG[world() - 1])
    enter_room(Vector2i.ZERO, Vector2i.ZERO)
    say("Уровень " + label() + " — " + Ctl.WORLDS[world() - 1].n)

func next_level() -> void:
    level += 1
    start_level()

func entry(via: Vector2i) -> Vector2:
    if via == Vector2i.UP:
        return Vector2(480, 10 * T - 30)
    if via == Vector2i.DOWN:
        return Vector2(480, T + 30)
    if via == Vector2i.LEFT:
        return Vector2(19 * T - 30, 264)
    return Vector2(T + 30, 264)

func enter_room(c: Vector2i, via: Vector2i) -> void:
    if room != null:
        room.queue_free()
    cell = c
    offer_text = ""
    dungeon.rooms[c].visited = true
    player.position = Vector2(480, 264) if via == Vector2i.ZERO else entry(via)
    room = ROOM.instantiate()
    room.game = self
    room.data = dungeon.rooms[c]
    add_child(room)
    move_child(room, 0)

func _process(dt: float) -> void:
    msg_t = max(0.0, msg_t - dt)
    shake = max(0.0, shake - 40.0 * dt)
    cam.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake
    if state != "play":
        if Input.is_key_pressed(KEY_R):
            new_game()
        return
    if player.hp <= 0:
        if player.has_perk("second") and not player.revived:
            player.revived = true
            player.hp = maxi(1, int(player.hpm * 0.5))
            player.inv = 2.0
            say("Второе дыхание!")
        else:
            state = "dead"
            return
    var data = dungeon.rooms[cell]
    if not data.cleared:
        if room.alive() == 0:
            data.cleared = true
            if data.type == "boss":
                say("Босс повержен! Войдите в портал")
                room.spawn_portal()
            else:
                say("Комната зачищена")
                if randf() < 0.4:
                    room.spawn_pickup("chest", Vector2(480, 264))
        return
    var p = player.position
    for d in data.doors:
        var go = false
        if d == Vector2i.UP:
            go = p.y < T * 0.9 and absf(p.x - 480.0) < T
        elif d == Vector2i.DOWN:
            go = p.y > 10.1 * T and absf(p.x - 480.0) < T
        elif d == Vector2i.LEFT:
            go = p.x < T * 0.9 and absf(p.y - 264.0) < 1.6 * T
        else:
            go = p.x > 19.1 * T and absf(p.y - 264.0) < 1.6 * T
        if go:
            enter_room(cell + d, d)
            return

func _input(ev) -> void:
    if ev.is_action_pressed("pause") and state == "play":
        pause_game()
        get_viewport().set_input_as_handled()
        return
    if state != "play":
        if (ev is InputEventScreenTouch or ev is InputEventMouseButton) and ev.pressed:
            new_game()
        return
    if ev is InputEventScreenTouch:
        touch = true
        var pos = ev.position
        if ev.pressed:
            if pos.x < 420.0 and joy_id < 0:
                joy_id = ev.index
                joy_o = pos
                joy_v = Vector2.ZERO
            elif pos.distance_to(Vector2(760, 330)) < 56.0:
                dash_req = true
            elif pos.distance_to(Vector2(700, 450)) < 44.0:
                swap_req = true
            elif pos.distance_to(Vector2(620, 450)) < 44.0:
                interact_req = offer_text != ""
            elif pos.x >= 420.0 and atk_id < 0:
                atk_id = ev.index
        else:
            if ev.index == joy_id:
                joy_id = -1
                joy_v = Vector2.ZERO
            if ev.index == atk_id:
                atk_id = -1
    elif ev is InputEventScreenDrag and ev.index == joy_id:
        joy_v = ((ev.position - joy_o) / 64.0).limit_length(1.0)

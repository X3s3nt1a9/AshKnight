extends Node2D
# Комната: стены, двери, ящики, ловушки, враги
const T = 48
const COLS = 20
const ROWS = 11
const DOORS = {
    Vector2i.UP: [Vector2i(9, 0), Vector2i(10, 0)],
    Vector2i.DOWN: [Vector2i(9, 10), Vector2i(10, 10)],
    Vector2i.LEFT: [Vector2i(0, 4), Vector2i(0, 5), Vector2i(0, 6)],
    Vector2i.RIGHT: [Vector2i(19, 4), Vector2i(19, 5), Vector2i(19, 6)],
}
const ENEMY = preload("res://scenes/enemy.tscn")
const PICK = preload("res://scenes/pickup.tscn")
const PORTAL = preload("res://scenes/portal.tscn")
const SHOP = preload("res://scenes/shop.tscn")
const DROP = preload("res://scenes/weapon_drop.tscn")
const HAZARD = preload("res://scenes/hazard.tscn")
var game
var data
var crates = {}
var traps = []
var door_cells = {}
var clock = 0.0

func _ready() -> void:
    for d in data.doors:
        for c in DOORS[d]:
            door_cells[c] = d
    var lay = layout(data.seed % 5)
    var plain = data.type == "start" or data.type == "chest" or data.type == "exit" or data.type == "shop"
    if not plain:
        traps = lay[1]
        if not data.has("built"):
            data.built = true
            for c in lay[0]:
                data.crates[c] = 3
    crates = data.crates
    if not data.cleared:
        spawn_wave()
    if data.type == "chest" and not data.has("taken"):
        spawn_pickup("chest", Vector2(480, 264))
    if data.type == "exit":
        spawn_portal()
    if data.type == "shop":
        add_child(SHOP.instantiate())
    if not data.has("drops"):
        data.drops = []
    for dd in data.drops:
        spawn_drop(dd)

# шаблоны расстановки: [ящики, ловушки], двери остаются свободными
func layout(k: int) -> Array:
    var c = []
    var tr = []
    if k == 0:
        for x in [5, 7, 12, 14]:
            for y in [3, 7]:
                c.append(Vector2i(x, y))
        for x in [4, 5, 6, 13, 14, 15]:
            tr.append(Vector2i(x, 5))
    elif k == 1:
        for x in [3, 4, 15, 16]:
            for y in [2, 3, 7, 8]:
                c.append(Vector2i(x, y))
        for x in [8, 9, 10, 11]:
            tr.append(Vector2i(x, 5))
    elif k == 2:
        for x in [6, 7, 8, 11, 12, 13]:
            for y in [3, 7]:
                c.append(Vector2i(x, y))
        for y in [4, 6]:
            c.append(Vector2i(6, y))
            c.append(Vector2i(13, y))
        for x in range(7, 13):
            tr.append(Vector2i(x, 5))
    elif k == 3:
        for x in [3, 4, 5, 6, 7, 12, 13, 14, 15, 16]:
            c.append(Vector2i(x, 3))
            c.append(Vector2i(x, 7))
        for x in [3, 4, 5, 14, 15, 16]:
            tr.append(Vector2i(x, 5))
    else:
        for x in [3, 4, 5, 6, 13, 14, 15, 16]:
            for y in range(2, 9):
                if (x + y) % 2 == 0:
                    c.append(Vector2i(x, y))
        for y in [3, 4, 6, 7]:
            tr.append(Vector2i(9, y))
            tr.append(Vector2i(10, y))
    return [c, tr]

func spawn_wave() -> void:
    var wd = Ctl.WORLDS[game.world() - 1]
    if data.type == "boss":
        add_enemy(wd.boss, Vector2(480, 150))
        return
    for i in mini(3 + game.level, 9):
        add_enemy(wd.mobs[i % wd.mobs.size()], free_pos())

func add_enemy(kind: String, pos: Vector2) -> void:
    var e = ENEMY.instantiate()
    e.kind = kind
    e.position = pos
    add_child(e)

func free_pos() -> Vector2:
    for i in 60:
        var c = Vector2i(randi_range(2, COLS - 3), randi_range(2, ROWS - 3))
        var w = (Vector2(c) + Vector2(0.5, 0.5)) * T
        if not crates.has(c) and not traps.has(c) and w.distance_to(game.player.position) > 220.0:
            return w
    return Vector2(480, 200)

func spawn_pickup(kind: String, pos: Vector2) -> void:
    var p = PICK.instantiate()
    p.kind = kind
    p.position = pos
    add_child(p)

# оружие на полу хранится в данных комнаты, поэтому не пропадает при выходе и возвращении
func spawn_drop(dd: Dictionary) -> void:
    var n = DROP.instantiate()
    n.d = dd
    add_child(n)

func add_drop(id: String, pos: Vector2) -> void:
    var dd = {"id": id, "pos": pos}
    data.drops.append(dd)
    spawn_drop(dd)

func open_chest(pos: Vector2) -> void:
    var pl = game.player
    var r = randi() % 5
    var ids = Ctl.weapon_pool(game.world(), pl.slots)
    for dd in data.drops:
        while ids.has(dd.id):
            ids.erase(dd.id)
    if r >= 3 and not ids.is_empty():
        var id = ids[randi() % ids.size()]
        add_drop(id, pos)
        game.say("Из сундука выпало оружие: " + Ctl.WEAPONS[id].n)
    elif r == 0:
        pl.hpm += 1
        pl.hp = pl.hpm
        game.say("Сердце: +1 к здоровью")
    elif r == 1:
        pl.bonus += 1
        game.say("Закалка: +1 к урону")
    else:
        pl.coins += 10
        game.say("Кошель: +10 монет")

# опасная зона боссов: метка-предупреждение, затем удар
func add_hazard(pos: Vector2, sz: Vector2, delay: float) -> void:
    var h = HAZARD.instantiate()
    h.position = pos
    h.size = sz
    h.delay = delay
    add_child(h)

func spawn_portal() -> void:
    var p = PORTAL.instantiate()
    p.position = Vector2(480, 264)
    add_child(p)

func alive() -> int:
    return get_tree().get_nodes_in_group("enemies").size()

func solid(pos: Vector2) -> bool:
    var c = Vector2i(int(floor(pos.x / T)), int(floor(pos.y / T)))
    if c.x < 0 or c.y < 0 or c.x >= COLS or c.y >= ROWS:
        return true
    if door_cells.has(c):
        return not data.cleared
    if c.x == 0 or c.y == 0 or c.x == COLS - 1 or c.y == ROWS - 1:
        return true
    return crates.has(c)

func move(pos: Vector2, v: Vector2, r: float) -> Vector2:
    if free_at(pos + Vector2(v.x, 0.0), r):
        pos.x += v.x
    if free_at(pos + Vector2(0.0, v.y), r):
        pos.y += v.y
    return pos

func free_at(pos: Vector2, r: float) -> bool:
    for o in [Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
        if solid(pos + o):
            return false
    return true

# удар по ящику в точке; true, если там был ящик
func hit(pos: Vector2, dmg: int) -> bool:
    var c = Vector2i(int(floor(pos.x / T)), int(floor(pos.y / T)))
    if not crates.has(c):
        return false
    crates[c] -= dmg
    if crates[c] <= 0:
        crates.erase(c)
        if randf() < 0.25:
            spawn_pickup("coin", (Vector2(c) + Vector2(0.5, 0.5)) * T)
    return true

# 0 — шипы убраны, 1 — предупреждение, 2 — активны
func trap_state(c: Vector2i) -> int:
    var ph = fmod(clock + float(c.x + c.y) * 0.12, 2.6)
    return 0 if ph < 1.6 else (1 if ph < 2.1 else 2)

func _process(dt: float) -> void:
    clock += dt
    if game.state == "play":
        var pp = game.player.position
        var pc = Vector2i(int(floor(pp.x / T)), int(floor(pp.y / T)))
        if traps.has(pc) and trap_state(pc) == 2 and not game.player.has_perk("traps"):
            game.player.hurt(1)
    queue_redraw()

func _draw() -> void:
    var w = game.world()
    for y in ROWS:
        for x in COLS:
            var c = Vector2i(x, y)
            var r = Rect2(Vector2(x, y) * T, Vector2(T, T))
            if door_cells.has(c):
                var d = door_cells[c]
                draw_texture_rect(Art.t["t%d_floor1" % w if data.cleared else ("door" if d.y != 0 else "door_v")], r, false)
            elif x == 0 or y == 0 or x == COLS - 1 or y == ROWS - 1:
                draw_texture_rect(Art.t["t%d_wall" % w], r, false)
            else:
                draw_texture_rect(Art.t["t%d_floor%d" % [w, (x + y * 3) % 2]], r, false)
    if data.cleared:
        for d in data.doors:
            var cs = DOORS[d]
            var a = Vector2(cs[0]) * T
            var b = (Vector2(cs[cs.size() - 1]) + Vector2.ONE) * T
            var rc = Rect2(a, b - a)
            var pulse = 0.5 + 0.5 * sin(clock * 4.0)
            draw_rect(rc, Color(1.0, 0.9, 0.5, 0.10 + 0.08 * pulse))
            draw_rect(rc, Color(0.96, 0.83, 0.4, 0.9), false, 3.0)
            var dd = Vector2(d)
            var mid = rc.get_center()
            var perp = dd.orthogonal()
            var tip = mid + dd * (14.0 + 4.0 * pulse)
            draw_colored_polygon(PackedVector2Array([tip, mid - dd * 6.0 + perp * 12.0, mid - dd * 6.0 - perp * 12.0]), Color(0.96, 0.83, 0.4, 0.9))
    for c in traps:
        var s = trap_state(c)
        var n = "spikes1" if (s == 2 or (s == 1 and int(clock * 10.0) % 2 == 0)) else "spikes0"
        draw_texture_rect(Art.t[n], Rect2(Vector2(c) * T, Vector2(T, T)), false)
    for c in crates:
        draw_texture_rect(Art.t["crate"], Rect2(Vector2(c) * T, Vector2(T, T)), false)

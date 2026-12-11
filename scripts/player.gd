extends Node2D
# Игрок: два слота оружия, авто-прицел, рывок, усиления забега
const PROJ = preload("res://scenes/projectile.tscn")
const STAR = preload("res://scenes/star.tscn")
var game
var hp = 6
var hpm = 6
var en = 100.0
var slots = ["sword", "crossbow"]
var weapon = 0
var cd = 0.0
var inv = 0.0
var dash_t = 0.0
var dash_cd = 0.0
var dash_v = Vector2.RIGHT
var face = Vector2.RIGHT
var coins = 0
var bonus = 0
var moving = false
var anim = 0.0
var swing_t = 0.0
var combo = 0
var combo_t = 0.0
var side = 1.0
var perks = []
var kills = 0
var revived = false
var body
var pivot
var wpn
var slash

func _ready() -> void:
    body = $Body
    pivot = $Pivot
    wpn = $Pivot/Weapon
    slash = $Slash

func reset() -> void:
    hp = 6
    hpm = 6
    en = 100.0
    slots = ["sword", "crossbow"]
    weapon = 0
    coins = 0
    bonus = 0
    inv = 0.0
    dash_cd = 0.0
    combo = 0
    combo_t = 0.0
    perks = []
    kills = 0
    revived = false

func wd() -> Dictionary:
    return Ctl.WEAPONS[slots[weapon]]

func give_weapon(id: String) -> void:
    slots[weapon] = id

func has_perk(id: String) -> bool:
    return perks.has(id)

func on_kill() -> void:
    kills += 1
    if has_perk("vamp") and kills % 8 == 0:
        hp = mini(hpm, hp + 1)

func hurt(n: int) -> void:
    if inv > 0.0:
        return
    hp -= n
    inv = 0.9
    game.shake = max(game.shake, 5.0)

func collect(k: String) -> String:
    if k == "coin":
        coins += 2 if has_perk("gold") else 1
    elif k == "hp":
        hp = mini(hpm, hp + 2)
    elif k == "mp":
        en = 100.0
    else:
        var r = randi() % 4
        if r == 0:
            hpm += 1
            hp = hpm
            return "Сердце: +1 к здоровью"
        if r == 1:
            bonus += 1
            return "Закалка: +1 к урону"
        var ids = []
        for w in Ctl.WEAPONS:
            if Ctl.WEAPONS[w].price > 0 and not slots.has(w):
                ids.append(w)
        if r == 2 or ids.is_empty():
            coins += 15
            return "Кошель: +15 монет"
        var id = ids[randi() % ids.size()]
        give_weapon(id)
        return "Оружие: " + Ctl.WEAPONS[id].n
    return ""

func _process(dt: float) -> void:
    if game == null or game.state != "play":
        return
    anim += dt
    var dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
    if game.joy_id >= 0:
        dir = game.joy_v
    moving = dir.length() > 0.1
    if Input.is_action_just_pressed("swap") or game.swap_req:
        weapon = 1 - weapon
    game.swap_req = false
    var want_dash = Input.is_action_just_pressed("dash") or game.dash_req
    game.dash_req = false
    var firing = Input.is_action_pressed("attack") or game.atk_id >= 0
    cd -= dt
    inv -= dt
    dash_cd -= dt
    swing_t -= dt
    combo_t -= dt
    en = min(100.0, en + 4.0 * dt)
    if dash_t > 0.0:
        dash_t -= dt
        position = game.room.move(position, dash_v * 560.0 * dt, 12.0)
    else:
        position = game.room.move(position, dir * 190.0 * dt, 12.0)
        if want_dash and dash_cd <= 0.0:
            dash_t = 0.16
            dash_cd = 0.7 if has_perk("dash") else 1.4
            inv = 0.3
            dash_v = dir.normalized() if moving else face
    var target = null
    var best = 560.0
    for e in get_tree().get_nodes_in_group("enemies"):
        var dd = e.position.distance_to(position)
        if dd < best:
            best = dd
            target = e
    if target != null:
        face = (target.position - position).normalized()
    elif moving:
        face = dir.normalized()
    var w = wd()
    var cst = w.cost * (0.5 if has_perk("cheap") else 1.0)
    if firing and cd <= 0.0 and dash_t <= 0.0 and en >= cst:
        cd = w.cd
        en -= cst
        if w.k == "melee":
            melee(w)
        elif w.k == "bolt":
            shoot(w)
        else:
            star(w, target)
    # визуал: выпад телом, взмах или выпад клинка, след из 3 кадров
    var p = 1.0 - clampf(swing_t / 0.2, 0.0, 1.0)
    var striking = swing_t > 0.0 and w.k == "melee"
    var thrust = striking and w.get("thrust", false)
    body.texture = Art.t["knight" + str(int(anim * 8.0) % 2 if moving else 0)]
    body.flip_h = face.x < 0.0
    body.position = face * 7.0 * sin(p * PI) if striking else Vector2.ZERO
    body.modulate = Color(1, 1, 1, 0.4 if (inv > 0.0 and int(anim * 20.0) % 2 == 0) else 1.0)
    wpn.texture = Art.t[w.s]
    wpn.scale = Vector2(3.0, -3.0 if face.x < 0.0 else 3.0)
    wpn.position = Vector2(24.0 + (22.0 * sin(p * PI) if thrust else 0.0), 0.0)
    if thrust:
        pivot.rotation = face.angle()
    elif striking:
        pivot.rotation = face.angle() + side * lerpf(-1.3, 1.3, p)
    else:
        pivot.rotation = face.angle() + (-0.9 * side if w.k == "melee" else 0.0)
    slash.visible = striking and not thrust
    if slash.visible:
        slash.texture = Art.t["slash%d" % clampi(int(p * 3.0), 0, 2)]
        slash.position = face * 34.0
        slash.rotation = face.angle()
        slash.scale = Vector2(3.0, 3.0 * side) * (1.5 if combo == 3 else 1.0)

func melee(w: Dictionary) -> void:
    combo = combo + 1 if combo_t > 0.0 and combo < 3 else 1
    combo_t = 0.55
    side = -side
    var heavy = combo == 3
    swing_t = 0.2
    if heavy:
        cd = w.cd * 1.4
    var dmg = (w.dmg + bonus) * (2 if heavy else 1)
    var reach = w.rng + (14.0 if heavy else 0.0) + (24.0 if has_perk("heavy") else 0.0)
    var hits = []
    for e in get_tree().get_nodes_in_group("enemies"):
        var d = e.position - position
        if d.length() < reach and d.normalized().dot(face) > (w.arc * 0.4 if heavy else w.arc):
            var dm = dmg
            if w.fx == "wave" and Ctl.BOSS_NAMES.has(e.kind):
                dm = int(dm * 1.5)
            e.hurt(dm, face, 320.0 if heavy else 220.0)
            if w.fx in ["burn", "poison", "slow"]:
                e.apply(w.fx)
            hits.append(e)
    var crate = false
    for k in [34.0, 56.0]:
        if game.room.hit(position + face * k, dmg):
            crate = true
    if w.fx == "chain" and not hits.is_empty():
        chain(hits[0], dmg)
    if w.fx == "wave" and heavy:
        var b = PROJ.instantiate()
        b.setup("slash1", true, position + face * 30.0, face * 420.0, dmg)
        b.pierce = true
        game.room.add_child(b)
    if not hits.is_empty() or crate:
        game.hitstop(0.07 if heavy else 0.045)
        game.shake = max(game.shake, 6.0 if heavy else 3.0)

# молния Мьёльнира перескакивает на ближайших врагов
func chain(first, dmg: int) -> void:
    var from = first
    var used = [first]
    for i in 3:
        var best = null
        var bd = 170.0
        for e in get_tree().get_nodes_in_group("enemies"):
            if not used.has(e) and e.position.distance_to(from.position) < bd:
                bd = e.position.distance_to(from.position)
                best = e
        if best == null:
            return
        var l = Line2D.new()
        l.add_point(from.position)
        l.add_point(best.position)
        l.width = 4.0
        l.default_color = Color("#9ad0ff")
        game.room.add_child(l)
        get_tree().create_timer(0.12).timeout.connect(l.queue_free)
        best.hurt(maxi(1, int(dmg * 0.5)))
        used.append(best)
        from = best

func shoot(w: Dictionary) -> void:
    var n = w.c
    for i in n:
        var a = 0.0 if n == 1 else lerpf(-w.spread, w.spread, float(i) / (n - 1))
        var b = PROJ.instantiate()
        b.setup("bolt", true, position + face * 16.0, face.rotated(a) * 540.0, w.dmg + bonus)
        if w.fx == "slow":
            b.fx = "slow"
            b.tint = Color(0.6, 0.9, 1.5)
        if w.fx == "burn":
            b.fx = "burn"
            b.tint = Color(1.5, 0.8, 0.5)
        game.room.add_child(b)

func star(w: Dictionary, target) -> void:
    var pos = target.position if target != null else position + face * 180.0
    for i in w.get("st", 3):
        var s = STAR.instantiate()
        s.dmg = w.dmg + bonus
        s.position = pos if i == 0 else pos + Vector2(randf_range(-60.0, 60.0), randf_range(-60.0, 60.0))
        game.room.add_child(s)

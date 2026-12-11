extends Node2D
# Враги и боссы: поведение из Ctl.ENEMIES. Босс выбирает атаки из своего списка, новые открываются по фазам (66% и 33% здоровья)
const PROJ = preload("res://scenes/projectile.tscn")
var kind = "skel"
var def = {}
var hp = 4
var hpm = 4
var cd = 1.0
var t = 0.0
var hit_t = 0.0
var knock = Vector2.ZERO
var fx = {}
var fx_t = 0.0
var wind = 0.0
var charging = 0.0
var charge_v = Vector2.ZERO
var last = ""
var pending = []
var game
var room
var body

func _ready() -> void:
    room = get_parent()
    game = room.game
    def = Ctl.ENEMIES[kind]
    hp = int(def.hp * (1.0 + 0.2 * (game.level - 1)))
    hpm = hp
    cd = randf_range(0.6, 1.6)
    t = randf() * 6.0
    body = $Body
    body.texture = Art.t[kind + "0"]
    add_to_group("enemies")

func fire(dir: Vector2, spd: float) -> void:
    var b = PROJ.instantiate()
    b.setup("orb", false, position, dir * spd, 1)
    room.add_child(b)

func ring(n: int, off: float, spd: float) -> void:
    for i in n:
        fire(Vector2.RIGHT.rotated(TAU * i / n + off), spd)

# статусы: горение и яд тикают раз в 0,5 с, заморозка замедляет вдвое
func apply(name: String) -> void:
    fx[name] = max(fx.get(name, 0.0), {"burn": 3.0, "poison": 5.0, "slow": 2.5}[name])

func hurt(n: int, dir: Vector2 = Vector2.ZERO, force: float = 0.0) -> void:
    hp -= n
    hit_t = 0.1
    knock += dir * force * (0.2 if def.beh == "boss" else 1.0)
    if hp <= 0:
        remove_from_group("enemies")
        game.player.on_kill()
        for i in (8 if def.beh == "boss" else (1 if randf() < 0.55 else 0)):
            room.spawn_pickup("coin", position + Vector2(randf_range(-22, 22), randf_range(-22, 22)))
        if randf() < 0.3:
            room.spawn_pickup("hp" if randf() < 0.5 else "mp", position)
        queue_free()

func _process(dt: float) -> void:
    if game.state != "play":
        return
    if fx.has("slow"):
        dt *= 0.5
    fx_t += dt
    if fx_t >= 0.5:
        fx_t = 0.0
        if fx.has("burn") or fx.has("poison"):
            hurt(1)
            if hp <= 0:
                return
    for k in fx.keys():
        fx[k] -= dt
        if fx[k] <= 0.0:
            fx.erase(k)
    t += dt
    cd -= dt
    hit_t = max(0.0, hit_t - dt)
    var pl = game.player
    var to = pl.position - position
    var d = to.length()
    var dn = to.normalized()
    for q in pending:
        q.t -= dt
        if q.t <= 0.0:
            if q.k == "ring":
                ring(q.n, q.off, 150.0)
            else:
                fire(dn, 240.0)
    pending = pending.filter(func(x): return x.t > 0.0)
    var r = 20.0 if def.beh == "boss" else 12.0
    match def.beh:
        "chase":
            position = room.move(position, dn * (def.spd + 4.0 * game.level) * dt, r)
            if d < 30.0:
                pl.hurt(def.dmg)
        "bomb":
            position = room.move(position, dn * def.spd * dt, r)
            if d < 34.0:
                pl.hurt(def.dmg)
                hurt(9999)
                return
        "shoot":
            var mv = dn.orthogonal() * sin(t)
            if d < 230.0:
                mv -= dn
            elif d > 320.0:
                mv += dn
            position = room.move(position, mv.normalized() * def.spd * dt, r)
            if cd <= 0.0:
                cd = 1.8
                for i in def.shots:
                    fire(dn.rotated((i - (def.shots - 1) * 0.5) * 0.25), 200.0)
        "turret":
            if cd <= 0.0:
                cd = 2.0
                for i in 4:
                    fire(Vector2.RIGHT.rotated(PI * 0.5 * i + t), 170.0)
        _:
            boss(dt, dn, d, pl, r)
    position = room.move(position, knock * dt, 12.0)
    knock = knock.lerp(Vector2.ZERO, min(1.0, 10.0 * dt))
    body.texture = Art.t[kind + str(int(t * 6.0) % 2)]
    body.flip_h = position.x > pl.position.x
    var tint = Color.WHITE
    if wind > 0.0:
        tint = Color(2.0, 0.6, 0.6)
    elif fx.has("burn"):
        tint = Color(1.5, 0.8, 0.5)
    elif fx.has("poison"):
        tint = Color(0.7, 1.4, 0.6)
    elif fx.has("slow"):
        tint = Color(0.7, 0.9, 1.5)
    body.modulate = Color(2, 2, 2) if hit_t > 0.0 else tint

func boss(dt: float, dn: Vector2, d: float, pl, r: float) -> void:
    var ph = 0 if hp > hpm * 0.66 else (1 if hp > hpm * 0.33 else 2)
    if wind > 0.0:
        wind -= dt
        if wind <= 0.0:
            charging = 0.5
            charge_v = dn
        return
    if charging > 0.0:
        charging -= dt
        position = room.move(position, charge_v * 430.0 * dt, r)
        if d < 56.0:
            pl.hurt(def.dmg)
        return
    position = room.move(position, dn * def.spd * (1.0 + 0.2 * ph) * dt, r)
    if d < 54.0:
        pl.hurt(def.dmg)
    if cd <= 0.0:
        cd = 2.2 - 0.35 * ph
        var pool = def.atk.slice(0, mini(3 + 2 * ph, def.atk.size()))
        var a = pool[randi() % pool.size()]
        if a == last:
            a = pool[(pool.find(a) + 1) % pool.size()]
        last = a
        attack(a, dn, ph, pl)

# ring — кольцо, fan — веер, spiral — три закрученных кольца, burst — очередь, charge — рывок с замахом,
# summon — призыв, beams — красные колонны, slam — удар по области, rain — дождь из зон
func attack(a: String, dn: Vector2, ph: int, pl) -> void:
    match a:
        "ring":
            ring(9 + 3 * ph, t, 150.0)
        "fan":
            for i in 7 + 2 * ph:
                fire(dn.rotated((i - (6 + 2 * ph) * 0.5) * 0.18), 230.0)
        "spiral":
            for k in 3:
                pending.append({"t": 0.3 * k, "k": "ring", "n": 8 + 2 * ph, "off": 0.4 * k})
        "burst":
            for k in 5:
                pending.append({"t": 0.12 * k, "k": "aim"})
        "charge":
            wind = 0.8
        "summon":
            if get_tree().get_nodes_in_group("enemies").size() < 6:
                var wd = Ctl.WORLDS[game.world() - 1]
                for k in 2:
                    room.add_enemy(wd.mobs[randi() % wd.mobs.size()], room.free_pos())
        "beams":
            for k in 4 + ph:
                room.add_hazard(Vector2(clampf(pl.position.x + (k - 2) * 96.0 + randf_range(-30.0, 30.0), 70.0, 890.0), 264.0), Vector2(48, 440), 0.9 + 0.1 * k)
        "slam":
            room.add_hazard(pl.position, Vector2(150, 150), 0.9)
            if ph >= 1:
                room.add_hazard(position, Vector2(170, 170), 0.9)
        "rain":
            for k in 8 + 2 * ph:
                room.add_hazard(Vector2(randf_range(80.0, 880.0), randf_range(80.0, 450.0)), Vector2(64, 64), 0.7 + 0.12 * k)

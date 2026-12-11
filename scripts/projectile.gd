extends Node2D
# Снаряд: болт игрока или шар врага
var kind = "bolt"
var friendly = true
var v = Vector2.ZERO
var dmg = 1
var life = 1.0
var room
var pierce = false
var fx = ""
var tint = Color.WHITE
var hits = []

func setup(k: String, f: bool, pos: Vector2, vel: Vector2, d: int) -> void:
    kind = k
    friendly = f
    position = pos
    v = vel
    dmg = d
    life = 1.0 if f else 4.0

func _ready() -> void:
    room = get_parent()
    var s = $Sprite
    s.texture = Art.t[kind]
    s.rotation = v.angle() if (kind == "bolt" or kind == "slash1") else 0.0
    s.modulate = tint

func _process(dt: float) -> void:
    if room.game.state != "play":
        return
    position += v * dt
    life -= dt
    if room.solid(position):
        if friendly:
            room.hit(position, dmg)
        queue_free()
        return
    if life <= 0.0:
        queue_free()
    elif friendly:
        for e in get_tree().get_nodes_in_group("enemies"):
            if e.position.distance_to(position) < 24.0 and not hits.has(e):
                e.hurt(dmg, v.normalized(), 90.0)
                if fx != "":
                    e.apply(fx)
                if pierce:
                    hits.append(e)
                else:
                    queue_free()
                    return
    elif position.distance_to(room.game.player.position) < 16.0:
        room.game.player.hurt(1)
        queue_free()

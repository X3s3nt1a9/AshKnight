extends Node2D
# Подбираемые предметы: монета, зелья, сундук
var kind = "coin"
var game
var room
var s
var t = 0.0

func _ready() -> void:
    room = get_parent()
    game = room.game
    s = $Sprite
    s.texture = Art.t[kind]
    t = randf() * 6.0

func _process(dt: float) -> void:
    t += dt
    s.position = Vector2(0, sin(t * 4.0) * 2.0)
    var pl = game.player
    var d = position.distance_to(pl.position)
    if kind != "chest" and d < (220.0 if pl.has_perk("gold") else 110.0):
        position += (pl.position - position).normalized() * 280.0 * dt
    if d < 26.0:
        if kind == "chest":
            room.data["taken"] = true
            room.open_chest(position)
        else:
            var m = pl.collect(kind)
            if m != "":
                game.say(m)
        queue_free()

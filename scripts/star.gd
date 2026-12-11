extends Node2D
# Падающая звезда (Очи Тьяцци): метка на полу, затем удар по области
var dmg = 4
var t = 0.0
var done = false
var room

func _ready() -> void:
    room = get_parent()

func _process(dt: float) -> void:
    if room.game.state != "play":
        return
    t += dt
    if t >= 0.7 and not done:
        done = true
        for e in get_tree().get_nodes_in_group("enemies"):
            if e.position.distance_to(position) < 72.0:
                e.hurt(dmg, (e.position - position).normalized(), 200.0)
        room.game.shake = max(room.game.shake, 5.0)
    if t >= 0.9:
        queue_free()
    queue_redraw()

func _draw() -> void:
    if not done:
        var r = 72.0 - t * 20.0
        draw_rect(Rect2(-r, -r, r * 2.0, r * 2.0), Color(1, 0.9, 0.4, 0.7), false, 3.0)
    else:
        draw_texture_rect(Art.t["orb"], Rect2(-72, -72, 144, 144), false, Color(1, 1, 0.7, 0.9))

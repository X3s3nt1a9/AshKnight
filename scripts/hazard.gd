extends Node2D
# Опасная зона от боссов: красная метка-предупреждение, затем удар по прямоугольнику
var size = Vector2(48, 48)
var delay = 0.9
var dmg = 1
var t = 0.0
var hit = false
var room

func _ready() -> void:
    room = get_parent()

func _process(dt: float) -> void:
    if room.game.state != "play":
        return
    t += dt
    if t >= delay and t < delay + 0.3 and not hit:
        if Rect2(position - size * 0.5, size).has_point(room.game.player.position):
            room.game.player.hurt(dmg)
            hit = true
    if t >= delay + 0.3:
        queue_free()
    queue_redraw()

func _draw() -> void:
    var r = Rect2(-size * 0.5, size)
    if t < delay:
        draw_rect(r, Color(1, 0.2, 0.2, 0.12 + 0.2 * t / delay))
        draw_rect(r, Color(1, 0.3, 0.3, 0.9), false, 3.0)
    else:
        draw_rect(r, Color(1, 0.15, 0.15, 0.85))

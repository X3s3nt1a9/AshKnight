extends Node2D
# Портал на следующий уровень (после победы над боссом)
var s
var t = 0.0
var used = false

func _ready() -> void:
    s = $Sprite

func _process(dt: float) -> void:
    t += dt
    s.scale = Vector2(4, 4) * (1.0 + 0.08 * sin(t * 5.0))
    s.rotation = t
    var game = get_parent().game
    if not used and position.distance_to(game.player.position) < 40.0:
        used = true
        game.portal_used()

extends Control
# Миникарта этажа (дочерний узел HUD)
func _process(_dt: float) -> void:
    queue_redraw()

func _draw() -> void:
    var game = get_parent().game
    if game == null or game.dungeon.is_empty():
        return
    draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.05, 0.09, 0.6))
    draw_rect(Rect2(Vector2.ZERO, size), Color("#8a5f16"), false, 2.0)
    for c in game.dungeon.rooms:
        var d = game.dungeon.rooms[c]
        var known = d.visited
        for dd in d.doors:
            if game.dungeon.rooms[c + dd].visited:
                known = true
        if known:
            var col = Color("#3a3346")
            if d.visited:
                col = Color("#7d8590")
            if d.type == "boss":
                col = Color("#b02a30")
            if d.type == "exit":
                col = Color("#5a9bd6")
            if d.type == "shop":
                col = Color("#e0a82e")
            if c == game.cell:
                col = Color("#f6d365")
            draw_rect(Rect2(43 + c.x * 12, 35 + c.y * 12, 10, 10), col)

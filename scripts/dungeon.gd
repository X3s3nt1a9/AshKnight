extends RefCounted
# Генератор этажа: комнаты на сетке, проходы во все четыре стороны

static func mk(kind: String) -> Dictionary:
    return {"doors": {}, "cleared": kind == "start", "visited": false, "type": kind, "crates": {}, "seed": randi()}

static func generate(level: int) -> Dictionary:
    var rooms = {Vector2i.ZERO: mk("start")}
    var cells = [Vector2i.ZERO]
    var dirs = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
    var want = 5 + mini(level, 4) + randi_range(0, 1)
    var guard = 0
    while cells.size() < want and guard < 500:
        guard += 1
        var c = cells[randi() % cells.size()]
        var d = dirs[randi() % 4]
        var n = c + d
        if not rooms.has(n):
            rooms[n] = mk("fight")
            cells.append(n)
            rooms[c].doors[d] = true
            rooms[n].doors[-d] = true
        elif randf() < 0.15:
            rooms[c].doors[d] = true
            rooms[n].doors[-d] = true
    var boss = cells[1]
    for c in cells:
        if absi(c.x) + absi(c.y) > absi(boss.x) + absi(boss.y):
            boss = c
    var stage = (level - 1) % 3 + 1
    rooms[boss].type = "boss" if stage == 3 else "exit"
    rooms[boss].cleared = stage != 3
    var others = []
    for c in cells:
        if c != Vector2i.ZERO and c != boss:
            others.append(c)
    if others.size() > 2:
        var tc = others[randi() % others.size()]
        rooms[tc].type = "chest"
        rooms[tc].cleared = true
    var fights = []
    for c in cells:
        if rooms[c].type == "fight":
            fights.append(c)
    if fights.size() > 1 and (stage == 2 or randf() < 0.3):
        var sc = fights[randi() % fights.size()]
        rooms[sc].type = "shop"
        rooms[sc].cleared = true
    return {"rooms": rooms, "boss": boss}

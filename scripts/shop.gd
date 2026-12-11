extends Node2D
# Торговец: два оружия и зелье; покупка клавишей E (на телефоне — кнопка КУПИТЬ)
var room
var game
var stock = []

func _ready() -> void:
    room = get_parent()
    game = room.game
    if not room.data.has("stock"):
        room.data.stock = make_stock()
    stock = room.data.stock

func _exit_tree() -> void:
    if game != null:
        game.offer_text = ""

func make_stock() -> Array:
    var ids = Ctl.weapon_pool(game.world(), game.player.slots)
    ids.shuffle()
    var s = []
    var seen = []
    for id in ids:
        if s.size() < 2 and not seen.has(id):
            seen.append(id)
            s.append({"k": "weapon", "id": id, "base": Ctl.WEAPONS[id].price, "sold": false})
    s.append({"k": "hp", "id": "hp", "base": 12, "sold": false})
    return s

func price(base: int) -> int:
    var p = int(base * (0.5 + 0.12 * (game.level - 1)))
    return int(p * 0.5) if game.player.has_perk("deal") else p

func spot(i: int) -> Vector2:
    return Vector2(330 + i * 150, 290)

func buy(i: int) -> void:
    var o = stock[i]
    var c = price(o.base)
    var pl = game.player
    if pl.coins < c:
        game.say("Не хватает монет")
        return
    pl.coins -= c
    o.sold = true
    if o.k == "weapon":
        var old = pl.slots[pl.weapon]
        pl.give_weapon(o.id)
        room.add_drop(old, pl.position + Vector2(0, 44))
        game.say("Куплено: " + Ctl.WEAPONS[o.id].n + " (прежнее лежит на полу)")
    else:
        pl.hp = mini(pl.hpm, pl.hp + 2)
        game.say("Вы чувствуете себя лучше")

func _process(_dt: float) -> void:
    game.offer_text = ""
    if game.state == "play":
        var near = -1
        for i in stock.size():
            if not stock[i].sold and spot(i).distance_to(game.player.position) < 56.0:
                near = i
        if near >= 0:
            var o = stock[near]
            var nm = "Целебное зелье (+2 сердца)"
            if o.k == "weapon":
                nm = Ctl.WEAPONS[o.id].n + ": " + Ctl.WEAPONS[o.id].d
            game.offer_text = "%s  •  %d мон.  •  E" % [nm, price(o.base)]
            if Input.is_action_just_pressed("interact") or game.interact_req:
                buy(near)
            game.interact_req = false
    queue_redraw()

func _draw() -> void:
    for i in stock.size():
        var o = stock[i]
        if o.sold:
            continue
        var p = spot(i)
        draw_rect(Rect2(p - Vector2(30, 30), Vector2(60, 60)), Color("#2a2433"))
        draw_rect(Rect2(p - Vector2(30, 30), Vector2(60, 60)), Color("#8a5f16"), false, 3.0)
        draw_texture_rect(Art.t[Ctl.WEAPONS[o.id].s if o.k == "weapon" else "hp"], Rect2(p - Vector2(24, 24), Vector2(48, 48)), false)
        draw_string(Art.font, p + Vector2(-30, 54), str(price(o.base)), HORIZONTAL_ALIGNMENT_CENTER, 60.0, 18, Color("#f6d365"))

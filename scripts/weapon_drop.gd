extends Node2D
# Оружие на полу: E меняет его с оружием в руках, а прежнее остаётся лежать на этом месте
var d
var room
var game
var s
var t = 0.0
var cool = 0.8
var shown = false

func _ready() -> void:
    room = get_parent()
    game = room.game
    position = d.pos
    s = $Sprite
    s.texture = Art.t[Ctl.WEAPONS[d.id].s]
    s.rotation = -0.6
    t = randf() * 6.0

func _exit_tree() -> void:
    if shown and game != null:
        game.offer_text = ""

func _process(dt: float) -> void:
    t += dt
    cool -= dt
    var w = Ctl.WEAPONS[d.id]
    s.texture = Art.t[w.s]
    s.position = Vector2(0, sin(t * 4.0) * 2.0)
    var pl = game.player
    var near = game.state == "play" and cool <= 0.0 and position.distance_to(pl.position) < 44.0
    if near and (game.offer_text == "" or shown):
        var cur = Ctl.WEAPONS[pl.slots[pl.weapon]]
        game.offer_text = "%s: %s  •  E — взять (заменит: %s)" % [w.n, w.d, cur.n]
        shown = true
        if Input.is_action_just_pressed("interact") or game.interact_req:
            var old = pl.slots[pl.weapon]
            pl.give_weapon(d.id)
            d.id = old
            cool = 0.8
            game.say("Взято: " + w.n)
        game.interact_req = false
    elif shown:
        game.offer_text = ""
        shown = false

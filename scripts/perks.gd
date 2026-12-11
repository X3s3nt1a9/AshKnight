extends Control
# Выбор усиления на портале: узлы лежат в perks.tscn, скрипт подставляет три варианта
var game
var ids = []

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    theme = Art.theme
    for i in 3:
        var b = $Center/V.get_node("B%d" % i)
        if i < ids.size():
            b.text = Ctl.PERKS[ids[i]][0] + "\n" + Ctl.PERKS[ids[i]][1]
            b.pressed.connect(game.pick_perk.bind(ids[i]))
        else:
            b.visible = false

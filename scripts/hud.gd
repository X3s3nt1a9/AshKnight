extends Control
# HUD: компактные узлы лежат в hud.tscn (видны в редакторе); скрипт только обновляет значения
var game
@onready var hearts = $Vitals/Box/Hearts
@onready var segs = $Vitals/Box/EnergyRow/Energy
@onready var coins = $Vitals/Box/CoinRow/Coins

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    theme = Art.theme
    var st = Art.box("#1a1520", "#8a5f16", 2, 4)
    for n in [$Vitals, $LevelPanel, $Prompt, $Message, $Slot0, $Slot1]:
        n.add_theme_stylebox_override("panel", st)
    for n in [$BossBar, $DashBar]:
        n.add_theme_stylebox_override("background", Art.box("#120d18", "#8a5f16", 1, 0))
    $BossBar.add_theme_stylebox_override("fill", Art.flat("#b02a30"))
    for s in ["normal", "hover", "pressed", "focus"]:
        $PauseBtn.add_theme_stylebox_override(s, st)
    $PauseBtn.pressed.connect(on_pause)
    $Version.text = "v" + str(ProjectSettings.get_setting("application/config/version"))

func on_pause() -> void:
    if game != null and game.state == "play":
        game.pause_game()

func _process(_dt: float) -> void:
    if game == null or game.dungeon.is_empty():
        return
    var p = game.player
    while hearts.get_child_count() < p.hpm:
        hearts.add_child(hearts.get_child(0).duplicate())
    for i in hearts.get_child_count():
        var h = hearts.get_child(i)
        h.visible = i < p.hpm
        h.texture = Art.t["heart" if i < p.hp else "heart_e"]
    for i in segs.get_child_count():
        segs.get_child(i).color = Color("#1d2a3c").lerp(Color("#3a8dde"), clampf((p.en - i * 10.0) / 10.0, 0.0, 1.0))
    coins.text = str(p.coins)
    var wd = Ctl.WORLDS[game.world() - 1]
    $LevelPanel/Level.text = game.label() + "  " + wd.n + " • " + wd.rank
    var king = null
    for e in get_tree().get_nodes_in_group("enemies"):
        if Ctl.BOSS_NAMES.has(e.kind):
            king = e
    $BossBar.visible = king != null
    $BossName.visible = king != null
    if king != null:
        $BossName.text = Ctl.BOSS_NAMES[king.kind]
        $BossBar.max_value = king.hpm
        $BossBar.value = king.hp
    for i in 2:
        var s = get_node("Slot%d" % i)
        s.modulate = Color(1.3, 1.2, 0.8) if p.weapon == i else Color(0.55, 0.55, 0.55)
        s.get_node("Icon").texture = Art.t[Ctl.WEAPONS[p.slots[i]].s]
    $WeaponName.text = Ctl.WEAPONS[p.slots[p.weapon]].n + " (Q)"
    $DashBar.value = 100.0 * (1.0 - clampf(p.dash_cd / 1.4, 0.0, 1.0))
    $Prompt.visible = game.offer_text != ""
    $Prompt/Text.text = game.offer_text
    $Message.visible = game.msg_t > 0.0
    $Message/Text.text = game.msg
    $Dead.visible = game.state == "dead"
    $Dead/Text.text = "ВЫ ПОГИБЛИ\nУровень %s   Монеты %d\nR или касание экрана — заново" % [game.label(), p.coins]
    $Win.visible = game.state == "won"
    $Win/Text.text = "ПОБЕДА!\nНидхёгг повержен, все миры пройдены\nМонеты: %d\nR или касание экрана — начать заново" % p.coins
    queue_redraw()

func panel(r: Rect2) -> void:
    draw_rect(r, Color("#120d18"))
    draw_rect(r.grow(-3), Color("#2a2433"))
    draw_rect(r, Color("#8a5f16"), false, 2.0)

func btn(c: Vector2, size: float, icon: String, label: String) -> void:
    var r = Rect2(c - Vector2(size, size) / 2.0, Vector2(size, size))
    panel(r)
    if icon != "":
        draw_texture_rect(Art.t[icon], Rect2(c - Vector2(24, 24), Vector2(48, 48)), false)
    if label != "":
        draw_string(Art.font, Vector2(r.position.x, c.y + 6.0), label, HORIZONTAL_ALIGNMENT_CENTER, size, 14, Color("#f4ead2"))

# сенсорные кнопки рисуются кодом (джойстик двигается)
func _draw() -> void:
    if game == null or not game.touch or game.state != "play":
        return
    var p = game.player
    var base = game.joy_o if game.joy_id >= 0 else Vector2(130, 410)
    draw_rect(Rect2(base - Vector2(64, 64), Vector2(128, 128)), Color(1, 1, 1, 0.25), false, 4.0)
    draw_rect(Rect2(base + game.joy_v * 64.0 - Vector2(24, 24), Vector2(48, 48)), Color(1, 1, 1, 0.5))
    btn(Vector2(860, 440), 100.0, Ctl.WEAPONS[p.slots[p.weapon]].s, "")
    btn(Vector2(760, 330), 112.0, "", "РЫВОК")
    btn(Vector2(700, 450), 80.0, "", "СМЕНА")
    if game.offer_text != "":
        btn(Vector2(620, 450), 80.0, "", "ДЕЙСТВИЕ")

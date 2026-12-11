extends Node
# Автозагрузка Art: текстуры, пиксельный шрифт и тема интерфейса
const NAMES = ["wall", "floor0", "floor1", "door", "door_v", "crate", "chest", "hp", "mp", "coin", "bolt", "orb", "sword", "slash0", "slash1", "slash2", "crossbow", "gram", "laev", "gung", "fang", "mjol", "ullr", "staff", "merchant", "spikes0", "spikes1", "portal", "heart", "heart_e", "knight0", "knight1", "skel0", "skel1", "mage0", "mage1", "king0", "king1"]
const EXTRA = ["t1_wall", "t1_floor0", "t1_floor1", "t2_wall", "t2_floor0", "t2_floor1", "t3_wall", "t3_floor0", "t3_floor1", "t4_wall", "t4_floor0", "t4_floor1", "wolf0", "wolf1", "draugr0", "draugr1", "imp0", "imp1", "bomber0", "bomber1", "root0", "root1", "fenrir0", "fenrir1", "surtr0", "surtr1", "nidhogg0", "nidhogg1", "kosa", "skadi", "ymir", "surt", "muspel", "nidh", "ash"]
var t = {}
var font
var theme = Theme.new()

func _ready() -> void:
    for n in NAMES + EXTRA:
        t[n] = load("res://art/%s.png" % n)
    font = ThemeDB.fallback_font
    if ResourceLoader.exists("res://art/pixel.ttf"):
        font = load("res://art/pixel.ttf")
        font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
    theme.default_font = font
    theme.default_font_size = 20
    theme.set_color("font_color", "Label", Color("#f4ead2"))
    theme.set_color("font_color", "Button", Color("#f4ead2"))
    theme.set_stylebox("normal", "Button", box("#2a2433", "#8a5f16"))
    theme.set_stylebox("hover", "Button", box("#3a3346", "#f6d365"))
    theme.set_stylebox("pressed", "Button", box("#120d18", "#f6d365"))
    theme.set_stylebox("focus", "Button", box("#3a3346", "#f6d365"))
    theme.set_stylebox("panel", "Panel", box("#2a2433", "#8a5f16"))
    theme.set_stylebox("panel", "PanelContainer", box("#2a2433", "#8a5f16"))
    theme.set_stylebox("background", "ProgressBar", box("#120d18", "#8a5f16"))
    theme.set_stylebox("fill", "ProgressBar", flat("#5a9bd6"))

func box(bg: String, bd: String, bw: int = 3, m: int = 10) -> StyleBoxFlat:
    var s = StyleBoxFlat.new()
    s.bg_color = Color(bg)
    s.border_color = Color(bd)
    s.set_border_width_all(bw)
    s.set_content_margin_all(m)
    return s

func flat(c: String) -> StyleBoxFlat:
    var s = StyleBoxFlat.new()
    s.bg_color = Color(c)
    return s

func sprite(n: String) -> Sprite2D:
    var s = Sprite2D.new()
    s.texture = t[n]
    s.scale = Vector2(3, 3)
    return s

extends Control
# Главное меню (mode = "main") и пауза (mode = "pause"); узлы лежат в menu.tscn
var mode = "main"
var game = null

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    Engine.time_scale = 1.0
    theme = Art.theme
    $Bg.color = Color("#120d18") if mode == "main" else Color(0.07, 0.05, 0.09, 0.85)
    $Center/Page/Version.text = "версия " + str(ProjectSettings.get_setting("application/config/version"))
    for r in Ctl.HELP:
        for i in 2:
            var l = Label.new()
            l.text = r[i]
            l.add_theme_font_size_override("font_size", 18)
            l.add_theme_color_override("font_color", Color("#f6d365") if i == 0 else Color("#f4ead2"))
            $Center/Page/Help.add_child(l)
    if mode == "pause" and game != null:
        var lines = []
        for id in game.player.perks:
            lines.append(Ctl.PERKS[id][0] + " — " + Ctl.PERKS[id][1])
        $Center/Page/Perks.text = "\n".join(lines)
    var b = $Center/Page/Buttons
    b.get_node("Start").pressed.connect(start)
    b.get_node("Resume").pressed.connect(resume)
    b.get_node("Controls").pressed.connect(show_page.bind("help"))
    b.get_node("ToMenu").pressed.connect(to_menu)
    b.get_node("Quit").pressed.connect(quit)
    b.get_node("Back").pressed.connect(show_page.bind("home"))
    show_page("home")

func _input(ev) -> void:
    if mode == "pause" and ev.is_action_pressed("pause"):
        get_viewport().set_input_as_handled()
        resume()

func show_page(pg: String) -> void:
    var home = pg == "home"
    var main = mode == "main"
    $Center/Page/Title.text = ("ПЕПЕЛЬНЫЙ РЫЦАРЬ" if main else "ПАУЗА") if home else "УПРАВЛЕНИЕ"
    $Center/Page/Heroes.visible = home and main
    $Center/Page/Perks.visible = home and not main and $Center/Page/Perks.text != ""
    $Center/Page/Help.visible = not home
    var b = $Center/Page/Buttons
    b.get_node("Start").visible = home and main
    b.get_node("Quit").visible = home and main and not (OS.has_feature("web") or OS.has_feature("mobile"))
    b.get_node("Resume").visible = home and not main
    b.get_node("ToMenu").visible = home and not main
    b.get_node("Controls").visible = home
    b.get_node("Back").visible = not home

func start() -> void:
    get_tree().change_scene_to_file("res://scenes/main.tscn")

func quit() -> void:
    get_tree().quit()

func resume() -> void:
    if game != null:
        game.resume()

func to_menu() -> void:
    get_tree().paused = false
    Engine.time_scale = 1.0
    get_tree().change_scene_to_file("res://scenes/menu.tscn")

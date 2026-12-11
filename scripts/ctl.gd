extends Node
# Автозагрузка Ctl: действия ввода (InputMap, физические клавиши — работают и в русской раскладке) и справка
const HELP = [
    ["Движение", "W A S D / стрелки / левый стик"],
    ["Атака (авто-прицел)", "J, ЛКМ / геймпад X"],
    ["Рывок", "Space, K / геймпад B"],
    ["Сменить оружие", "Q, Tab / геймпад Y"],
    ["Действие: взять оружие, купить", "E / геймпад A / кнопка ДЕЙСТВИЕ"],
    ["Пауза", "Esc / Start"],
    ["Заново после гибели", "R / касание экрана"],
    ["Телефон", "слева джойстик, справа атака, кнопки РЫВОК и СМЕНА"],
]

# миры: rank — ступень сложности мира; mobs — враги мира; boss — босс мира
const WORLDS = [
    {"n": "Катакомбы Пепла", "rank": "Новичок", "mobs": ["skel", "mage"], "boss": "king"},
    {"n": "Ледяной фьорд", "rank": "Воин", "mobs": ["wolf", "draugr", "mage"], "boss": "fenrir"},
    {"n": "Огненные залы", "rank": "Герой", "mobs": ["imp", "bomber", "skel"], "boss": "surtr"},
    {"n": "Корни Иггдрасиля", "rank": "Легенда", "mobs": ["root", "wolf", "imp"], "boss": "nidhogg"},
]
# враги: beh — поведение (chase, bomb, shoot, turret, boss), pat — узор атаки босса
const ENEMIES = {
    "skel": {"hp": 4, "spd": 72.0, "beh": "chase", "dmg": 1},
    "wolf": {"hp": 3, "spd": 125.0, "beh": "chase", "dmg": 1},
    "draugr": {"hp": 9, "spd": 52.0, "beh": "chase", "dmg": 2},
    "bomber": {"hp": 3, "spd": 95.0, "beh": "bomb", "dmg": 2},
    "mage": {"hp": 3, "spd": 62.0, "beh": "shoot", "shots": 1, "dmg": 1},
    "imp": {"hp": 4, "spd": 75.0, "beh": "shoot", "shots": 3, "dmg": 1},
    "root": {"hp": 7, "spd": 0.0, "beh": "turret", "dmg": 1},
    "king": {"hp": 55, "spd": 42.0, "beh": "boss", "dmg": 2, "atk": ["ring", "summon", "beams", "fan", "spiral", "slam"]},
    "fenrir": {"hp": 75, "spd": 85.0, "beh": "boss", "dmg": 2, "atk": ["fan", "charge", "ring", "beams", "summon", "burst"]},
    "surtr": {"hp": 95, "spd": 40.0, "beh": "boss", "dmg": 2, "atk": ["spiral", "slam", "rain", "ring", "beams", "fan"]},
    "nidhogg": {"hp": 120, "spd": 55.0, "beh": "boss", "dmg": 3, "atk": ["fan", "charge", "rain", "ring", "summon", "spiral", "beams", "slam"]},
}
const BOSS_NAMES = {"king": "КОРОЛЬ ПЕПЛА", "fenrir": "ФЕНРИР", "surtr": "СУРТ", "nidhogg": "НИДХЁГГ"}

# оружие: k — тип (melee, bolt, star), fx — эффект, price — цена у торговца (0 — стартовое)
const WEAPONS = {
    "sword": {"w": 1, "n": "Меч дозорного", "s": "sword", "k": "melee", "dmg": 3, "cd": 0.3, "cost": 0.0, "rng": 78.0, "arc": 0.4, "fx": "", "price": 0, "d": "комбо из трёх ударов"},
    "crossbow": {"w": 1, "n": "Арбалет", "s": "crossbow", "k": "bolt", "dmg": 2, "cd": 0.3, "cost": 10.0, "c": 1, "spread": 0.0, "fx": "", "price": 0, "d": "один выстрел — одно деление энергии"},
    "gram": {"w": 1, "n": "Грам", "s": "gram", "k": "melee", "dmg": 4, "cd": 0.34, "cost": 0.0, "rng": 84.0, "arc": 0.35, "fx": "wave", "price": 70, "d": "3-й удар шлёт волну, ×1.5 по боссам"},
    "laev": {"w": 1, "n": "Лэватейн", "s": "laev", "k": "melee", "dmg": 3, "cd": 0.32, "cost": 0.0, "rng": 80.0, "arc": 0.4, "fx": "burn", "price": 55, "d": "поджигает врагов"},
    "gung": {"w": 2, "n": "Гунгнир", "s": "gung", "k": "melee", "dmg": 4, "cd": 0.5, "cost": 0.0, "rng": 135.0, "arc": 0.85, "thrust": true, "fx": "", "price": 60, "d": "длинный выпад сквозь строй"},
    "fang": {"w": 1, "n": "Клык Фафнира", "s": "fang", "k": "melee", "dmg": 2, "cd": 0.16, "cost": 0.0, "rng": 62.0, "arc": 0.25, "fx": "poison", "price": 50, "d": "быстрые удары, яд"},
    "mjol": {"w": 3, "n": "Мьёльнир", "s": "mjol", "k": "melee", "dmg": 5, "cd": 0.65, "cost": 0.0, "rng": 80.0, "arc": 0.3, "fx": "chain", "price": 80, "d": "молния прыгает по врагам"},
    "ullr": {"w": 2, "n": "Лук Ульра", "s": "ullr", "k": "bolt", "dmg": 2, "cd": 0.5, "cost": 10.0, "c": 3, "spread": 0.2, "fx": "slow", "price": 65, "d": "веер ледяных стрел"},
    "thja": {"w": 3, "n": "Очи Тьяцци", "s": "staff", "k": "star", "dmg": 5, "cd": 0.9, "cost": 10.0, "fx": "", "price": 75, "d": "звёзды падают с неба"},
    "kosa": {"w": 1, "n": "Коса Хель", "s": "kosa", "k": "melee", "dmg": 4, "cd": 0.38, "cost": 0.0, "rng": 92.0, "arc": 0.0, "fx": "poison", "price": 55, "d": "широкий взмах, яд"},
    "skadi": {"w": 2, "n": "Секира Скади", "s": "skadi", "k": "melee", "dmg": 6, "cd": 0.55, "cost": 0.0, "rng": 84.0, "arc": 0.3, "fx": "slow", "price": 70, "d": "тяжёлый удар, замедляет"},
    "ymir": {"w": 2, "n": "Иней Имира", "s": "ymir", "k": "bolt", "dmg": 2, "cd": 0.55, "cost": 10.0, "c": 5, "spread": 0.5, "fx": "slow", "price": 75, "d": "ледяной веер из 5 осколков"},
    "surt": {"w": 3, "n": "Меч Сурта", "s": "surt", "k": "melee", "dmg": 7, "cd": 0.36, "cost": 0.0, "rng": 88.0, "arc": 0.35, "fx": "burn", "price": 90, "d": "пылающий клинок"},
    "muspel": {"w": 3, "n": "Лук Муспельхейма", "s": "muspel", "k": "bolt", "dmg": 3, "cd": 0.45, "cost": 10.0, "c": 2, "spread": 0.12, "fx": "burn", "price": 85, "d": "огненные стрелы"},
    "nidh": {"w": 4, "n": "Клык Нидхёгга", "s": "nidh", "k": "melee", "dmg": 8, "cd": 0.34, "cost": 0.0, "rng": 86.0, "arc": 0.35, "fx": "poison", "price": 110, "d": "ядовитый клык дракона"},
    "ash": {"w": 4, "n": "Ясеневый посох", "s": "ash", "k": "star", "dmg": 6, "cd": 0.9, "cost": 10.0, "st": 5, "fx": "", "price": 100, "d": "пять звёзд с неба"},
}

# усиления на весь забег (выбираются на порталах уровней x-1 и x-3)
const PERKS = {
    "traps": ["Подошвы из пепла", "Невосприимчивость к ловушкам"],
    "vamp": ["Жажда крови", "Каждое 8-е убийство лечит 1 сердце"],
    "dash": ["Тень волка", "Рывок восстанавливается вдвое быстрее"],
    "second": ["Второе дыхание", "Один раз за забег воскресает с половиной здоровья"],
    "cheap": ["Лёгкий арбалет", "Оружие тратит вдвое меньше энергии"],
    "gold": ["Золотая жила", "Монеты притягиваются издалека и стоят вдвое больше"],
    "heavy": ["Тяжёлая рука", "Оружие ближнего боя бьёт дальше"],
    "deal": ["Торговая жилка", "Скидка 50% у торговца"],
}

func _ready() -> void:
    for a in ["move_left", "move_right", "move_up", "move_down", "attack", "dash", "swap", "pause", "interact"]:
        if not InputMap.has_action(a):
            InputMap.add_action(a, 0.3)
    keys("move_left", [KEY_A, KEY_LEFT])
    keys("move_right", [KEY_D, KEY_RIGHT])
    keys("move_up", [KEY_W, KEY_UP])
    keys("move_down", [KEY_S, KEY_DOWN])
    keys("attack", [KEY_J])
    keys("dash", [KEY_SPACE, KEY_K])
    keys("swap", [KEY_Q, KEY_TAB])
    keys("pause", [KEY_ESCAPE])
    keys("interact", [KEY_E])
    var m = InputEventMouseButton.new()
    m.button_index = MOUSE_BUTTON_LEFT
    InputMap.action_add_event("attack", m)
    axis("move_left", JOY_AXIS_LEFT_X, -1.0)
    axis("move_right", JOY_AXIS_LEFT_X, 1.0)
    axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
    axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
    pad("attack", JOY_BUTTON_X)
    pad("dash", JOY_BUTTON_B)
    pad("swap", JOY_BUTTON_Y)
    pad("pause", JOY_BUTTON_START)
    pad("interact", JOY_BUTTON_A)

# оружие, доступное в мире: прежних миров и текущего (текущий мир выпадает чаще)
func weapon_pool(world: int, owned: Array) -> Array:
    var ids = []
    for k in WEAPONS:
        var w = WEAPONS[k]
        if w.price > 0 and w.w <= world and not owned.has(k):
            ids.append(k)
            if w.w == world:
                ids.append(k)
    return ids

func keys(action: String, codes: Array) -> void:
    for c in codes:
        var e = InputEventKey.new()
        e.physical_keycode = c
        InputMap.action_add_event(action, e)

func axis(action: String, ax: int, v: float) -> void:
    var e = InputEventJoypadMotion.new()
    e.axis = ax
    e.axis_value = v
    InputMap.action_add_event(action, e)

func pad(action: String, b: int) -> void:
    var e = InputEventJoypadButton.new()
    e.button_index = b
    InputMap.action_add_event(action, e)

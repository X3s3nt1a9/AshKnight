# Пепельный рыцарь 0.1.4.1 (Godot 4.3+)
Открыть `project.godot`, F5 (при первом запуске редактор сам импортирует PNG и шрифт).
Игра стартует с главного меню; в игре Esc — пауза. Справка по клавишам — в разделе «Управление».
Структура: scenes/ (menu, main, room, player, enemy, projectile, pickup, portal, hud), scripts/ (по скрипту на сцену; dungeon.gd — генератор этажа, art.gd — текстуры, шрифт и тема, ctl.gd — действия ввода).
Шрифт: art/pixel.ttf (Pixelify Sans, лицензия OFL). Если файла нет, используется шрифт Godot по умолчанию.
Спрайты: art/, генератор tools/make_art.py.

extends Control

# Переменные для отслеживания игровой статистики
var hints_count = 3
var can_skip_level = true

# Ссылки на элементы интерфейса
@onready var hints_counter = $HBoxContainer/HintsContainer/HintsCounter
@onready var skip_button = $HBoxContainer/SkipButton
@onready var restart_button = $HBoxContainer/RestartButton
@onready var back_button = $HBoxContainer/BackButton

func _ready():
	# Подключаем сигналы нажатия кнопок
	restart_button.pressed.connect(_on_restart_button_pressed)
	back_button.pressed.connect(_on_back_button_pressed)
	skip_button.pressed.connect(_on_skip_button_pressed)
	
	# Инициализируем отображение подсказок
	update_hints_display()

func update_hints_display():
	hints_counter.text = str(hints_count)

func _on_restart_button_pressed():
	# Вызываем функцию перезапуска уровня из level_manager
	var level_manager = get_level_manager()
	if level_manager and level_manager.has_method("restart_level"):
		level_manager.restart_level()

func _on_back_button_pressed():
	# Возврат в главное меню
	# В полной реализации здесь будет переход на сцену главного меню
	print("Возврат в главное меню")
	var level_manager = get_level_manager()
	if level_manager and level_manager.has_method("return_to_main_menu"):
		level_manager.return_to_main_menu()
	elif level_manager and level_manager.has_method("restart_level"):
		level_manager.restart_level()

func _on_skip_button_pressed():
	# Пропуск уровня
	# В полной реализации здесь будет логика показа рекламы и перехода на следующий уровень
	print("Пропуск уровня")
	var level_manager = get_level_manager()
	if level_manager and level_manager.has_method("skip_level"):
		level_manager.skip_level()
	elif level_manager and level_manager.has_method("restart_level"):
		level_manager.restart_level()

func get_level_manager():
	var current_node = get_parent()
	while current_node:
		if current_node.has_method("restart_level") or current_node.has_method("skip_level") or current_node.has_method("return_to_main_menu"):
			return current_node
		current_node = current_node.get_parent()
	return null

# Публичные методы для управления подсказками из level_manager
func set_hints(value):
	hints_count = value
	update_hints_display()

func use_hint():
	if hints_count > 0:
		hints_count -= 1
		update_hints_display()
		return true
	return false

func add_hint():
	hints_count += 1
	update_hints_display()

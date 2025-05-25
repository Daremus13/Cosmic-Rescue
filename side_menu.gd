extends Control

# Переменные для отслеживания игровой статистики
var lives = 3
var level_number = 1
var elapsed_time = 0
var timer_active = true

# Ссылки на элементы интерфейса
@onready var lives_label = $VBoxContainer/LivesContainer/LivesValue
@onready var level_label = $VBoxContainer/LevelContainer/LevelValue
@onready var time_label = $VBoxContainer/TimeContainer/TimeValue
@onready var restart_button = $VBoxContainer/RestartButton

func _ready():
	# Подключаем сигнал нажатия кнопки рестарта
	restart_button.pressed.connect(_on_restart_button_pressed)
	
	# Инициализируем отображение статистики
	update_lives_display()
	update_level_display()
	
	# Запускаем таймер для отсчета времени
	var timer = Timer.new()
	timer.name = "GameTimer"
	timer.wait_time = 1.0
	timer.autostart = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)

func _on_timer_timeout():
	if timer_active:
		elapsed_time += 1
		update_time_display()

func update_lives_display():
	lives_label.text = str(lives)

func update_level_display():
	level_label.text = str(level_number)

func update_time_display():
	var minutes = elapsed_time / 60
	var seconds = elapsed_time % 60
	time_label.text = "%02d:%02d" % [minutes, seconds]

func _on_restart_button_pressed():
	# Сбрасываем время
	elapsed_time = 0
	update_time_display()
	
	# Вызываем функцию перезапуска уровня из level_manager
	var level_manager = get_parent()
	if level_manager.has_method("restart_level"):
		level_manager.restart_level()

# Публичные методы для управления статистикой из level_manager
func set_lives(value):
	lives = value
	update_lives_display()

func set_level(value):
	level_number = value
	update_level_display()

func reset_timer():
	elapsed_time = 0
	update_time_display()

func pause_timer():
	timer_active = false

func resume_timer():
	timer_active = true

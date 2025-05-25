extends Button

func _ready():
	# Подключаем сигнал нажатия кнопки
	pressed.connect(_on_restart_button_pressed)
	
	# Устанавливаем размер и позицию кнопки
	size = Vector2(120, 60)
	position = Vector2(20, 20)  # Верхний левый угол экрана с небольшим отступом
	
	# Настраиваем внешний вид кнопки
	text = "Restart"
	
	# Делаем кнопку полупрозрачной
	modulate.a = 0.7

# Обработчик нажатия кнопки
func _on_restart_button_pressed():
	# Перезапускаем текущую сцену
	get_tree().reload_current_scene()

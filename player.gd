extends CharacterBody2D

# Константы для движения
const SPEED = 100.0
const JUMP_VELOCITY = -400.0
const MAX_FALL_SPEED = 500.0

# Направление движения: 1 = вправо, -1 = влево
var direction = 1
var is_moving = true
var is_alive = true

# Получаем гравитацию из настроек проекта
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready():
	# Добавляем игрока в группу для обнаружения другими объектами
	if not is_in_group("player"):
		add_to_group("player")

func _physics_process(delta):
	# Применяем гравитацию
	if not is_on_floor():
		velocity.y += gravity * delta
		# Ограничиваем максимальную скорость падения
		velocity.y = min(velocity.y, MAX_FALL_SPEED)
	
	# Если игрок жив и должен двигаться
	if is_alive and is_moving:
		# Устанавливаем горизонтальную скорость в зависимости от направления
		velocity.x = direction * SPEED
		
		# Проверяем столкновение со стеной
		if is_on_wall():
			# Меняем направление при столкновении со стеной
			direction *= -1
			velocity.x = direction * SPEED
	else:
		# Если игрок не должен двигаться, останавливаем его
		velocity.x = 0
	
	# Применяем движение
	move_and_slide()
	
	# Проверяем столкновения с другими объектами
	check_collisions()

func check_collisions():
	# Получаем все столкновения
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider == null:
			continue
		
		# Проверяем тип объекта, с которым столкнулись
		if collider.is_in_group("enemies"):
			# Столкновение с врагом (зомби)
			die()
		elif collider.is_in_group("collectible_item"):
			# Столкновение с предметом (обрабатывается в level_manager)
			pass
		elif collider.is_in_group("exit"):
			# Достигли выхода (обрабатывается в level_manager)
			pass

func die():
	# Обработка смерти игрока
	is_alive = false
	is_moving = false
	velocity = Vector2.ZERO
	
	# Здесь можно добавить анимацию смерти или другие эффекты
	
	# Перезагрузка уровня через небольшую задержку
	var timer = get_tree().create_timer(1.0)
	timer.timeout.connect(func(): get_tree().reload_current_scene())

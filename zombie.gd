extends CharacterBody2D

# Zombie enemy that patrols and attacks player

const SPEED = 50.0
const ATTACK_DAMAGE = 10
const HEALTH = 100
const MAX_FALL_SPEED = 500.0  # Максимальная скорость падения

var patrol_range = 200.0  # How far the zombie will patrol from its starting position
var direction = 1  # 1 = right, -1 = left
var start_position = Vector2.ZERO
var current_health = HEALTH
var is_attacking = false

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready():
	start_position = global_position
	add_to_group("enemies")
	
	# Проверяем наличие областей обнаружения и атаки
	var detection_area = get_node_or_null("DetectionArea")
	var attack_area = get_node_or_null("AttackArea")
	
	if detection_area:
		detection_area.body_entered.connect(on_detection_area_body_entered)
		detection_area.body_exited.connect(on_detection_area_body_exited)
	
	if attack_area:
		attack_area.body_entered.connect(on_attack_area_body_entered)
		attack_area.body_exited.connect(on_attack_area_body_exited)

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta
		# Ограничиваем максимальную скорость падения
		velocity.y = min(velocity.y, MAX_FALL_SPEED)
	else:
		# Если зомби на полу, сбрасываем вертикальную скорость
		velocity.y = 0

	# Handle patrol movement
	if not is_attacking:
		# Simple patrol: move back and forth within patrol_range
		if abs(global_position.x - start_position.x) > patrol_range:
			direction *= -1  # Reverse direction
		
		velocity.x = direction * SPEED
	else:
		# When attacking, move towards player
		var player = get_nearest_player()
		if player:
			direction = 1 if player.global_position.x > global_position.x else -1
			velocity.x = direction * SPEED * 1.5  # Move faster when attacking
		else:
			is_attacking = false  # No player to attack, resume patrol

	# Проверяем столкновение со стеной
	if is_on_wall():
		direction *= -1  # Меняем направление при столкновении со стеной
		velocity.x = direction * SPEED

	move_and_slide()

func get_nearest_player():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0]  # For simplicity, just return the first player
	return null

func on_detection_area_body_entered(body):
	if body.is_in_group("player"):
		is_attacking = true

func on_detection_area_body_exited(body):
	if body.is_in_group("player"):
		is_attacking = false

func on_attack_area_body_entered(body):
	if body.is_in_group("player"):
		# В полной игре здесь была бы логика нанесения урона игроку
		pass

func on_attack_area_body_exited(body):
	if body.is_in_group("player"):
		pass

func hit_by_explosion(damage):
	current_health -= damage
	if current_health <= 0:
		queue_free()

extends Node2D

# Manages the setup and state for a specific level.

const TILE_SIZE = 64

# Item types
enum Item { PLASMA_GRENADE }
# Enemy types
const ZombieScene = preload("res://zombie.tscn")
const TopMenuScene = preload("res://top_menu.tscn")

# Level-specific configuration
var current_level_id = "level_with_zombie" # Default to a new level for testing zombies
var player_lives = 3
var hints_count = 3

var levels_data = {
	"level1": {
		"width": 10, # tiles
		"height": 7, # tiles
		"player_start_grid": Vector2i(1, 3),
		"exit_grid": Vector2i(8, 3),
		"diggable_blocks": [
			Vector2i(3, 2), Vector2i(3, 3), Vector2i(3, 4),
			Vector2i(4, 3),
			Vector2i(5, 2), Vector2i(5, 4), 
			Vector2i(2,3), Vector2i(6,3)
		],
		"indestructible_blocks": [
			Vector2i(5, 3)
		],
		"items": [
			{"type": Item.PLASMA_GRENADE, "grid_pos": Vector2i(1,1)}
		],
		"zombies": [] # No zombies in level 1
	},
	"level_with_zombie": { # New level to test zombies
		"width": 15, # tiles
		"height": 10, # tiles
		"player_start_grid": Vector2i(1, 8),
		"exit_grid": Vector2i(13, 1),
		"diggable_blocks": [
			Vector2i(3,8), Vector2i(4,8), Vector2i(5,8), Vector2i(6,8), Vector2i(7,8), Vector2i(8,8),
			Vector2i(3,7), Vector2i(4,7), Vector2i(5,7), Vector2i(6,7), Vector2i(7,7),
			Vector2i(3,6), Vector2i(4,6), Vector2i(5,6),
			Vector2i(8,6), Vector2i(9,6), Vector2i(10,6), Vector2i(11,6), Vector2i(12,6),
			Vector2i(12,5), Vector2i(12,4), Vector2i(12,3), Vector2i(12,2),
			Vector2i(6,2), Vector2i(7,2), Vector2i(8,2), Vector2i(9,2), Vector2i(10,2), Vector2i(11,2)
		],
		"indestructible_blocks": [
			Vector2i(2,5), Vector2i(3,5), Vector2i(4,5), # Platform
			Vector2i(10,3), Vector2i(11,3) # Near exit
		],
		"items": [
			{"type": Item.PLASMA_GRENADE, "grid_pos": Vector2i(1,7)},
			{"type": Item.PLASMA_GRENADE, "grid_pos": Vector2i(10,5)}
		],
		"zombies": [
			{"start_grid_pos": Vector2i(5,5), "patrol_range": 100},
			{"start_grid_pos": Vector2i(10,8), "patrol_range": 150}
		]
	}
}

var level_data = {}
var player_inventory = {Item.PLASMA_GRENADE: 0}

@onready var player = null
var exit_area = null
var top_menu = null

# Переменные для обработки свайпов
var is_dragging = false
var last_dug_position = Vector2i(-1, -1)

# Ссылка на шаблон блока
var block_template = null

func _ready():
	# Ensure current_level_id is valid
	if not levels_data.has(current_level_id):
		current_level_id = levels_data.keys()[0]
	level_data = levels_data[current_level_id]
	
	# Получаем ссылку на шаблон блока
	block_template = get_node_or_null("BlockTemplate")
	if not block_template:
		push_error("BlockTemplate node not found!")
	
	# Ищем игрока
	player = get_node_or_null("Player")
	if player:
		# Устанавливаем начальную позицию игрока
		var player_spawn = get_node_or_null("PlayerSpawnPoint")
		if player_spawn:
			player.global_position = player_spawn.global_position
		else:
			reset_player_position()
		
		# Add player to a group for easy identification by zombies
		if not player.is_in_group("player"):
			player.add_to_group("player")
	else:
		push_error("Player node not found in Level!")

	setup_level()
	
	# Создаем верхнее меню
	create_top_menu()

# Функция для создания верхнего меню
func create_top_menu():
	# Создаем CanvasLayer для отображения UI поверх игры
	var canvas_layer = CanvasLayer.new()
	canvas_layer.name = "UILayer"
	add_child(canvas_layer)
	
	# Инстанцируем верхнее меню
	top_menu = TopMenuScene.instantiate()
	canvas_layer.add_child(top_menu)
	
	# Устанавливаем начальные значения
	top_menu.set_hints(hints_count)

# Функция для перезапуска уровня
func restart_level():
	# Сбрасываем инвентарь
	player_inventory[Item.PLASMA_GRENADE] = 0
	
	# Перезагружаем текущую сцену
	get_tree().reload_current_scene()

# Функция для пропуска уровня
func skip_level():
	# В полной реализации здесь будет логика перехода на следующий уровень
	# Временная реализация - перезапуск текущего уровня
	restart_level()

# Функция для возврата в главное меню
func return_to_main_menu():
	# В полной реализации здесь будет переход на сцену главного меню
	# Временная реализация - перезапуск текущего уровня
	restart_level()

# Функция для использования подсказки
func use_hint():
	if top_menu and top_menu.use_hint():
		# Логика применения подсказки
		# Например, показать ближайший путь к выходу или убрать опасный блок
		print("Подсказка использована")
		return true
	return false

# Функция для уменьшения количества жизней
func decrease_lives():
	player_lives -= 1
	
	if player_lives <= 0:
		# Game over logic
		restart_level()
	else:
		# Reset player position but don't restart level
		reset_player_position()

# Функция для сброса позиции игрока на начальную точку уровня
func reset_player_position():
	if player and level_data.has("player_start_grid"):
		var player_spawn = get_node_or_null("PlayerSpawnPoint")
		if player_spawn:
			player.global_position = player_spawn.global_position
		else:
			var start_pos = Vector2(level_data.player_start_grid.x * TILE_SIZE + TILE_SIZE/2, level_data.player_start_grid.y * TILE_SIZE + TILE_SIZE/2)
			player.global_position = start_pos
		
		# Сбрасываем скорость
		player.velocity = Vector2.ZERO

func setup_level():
	# Создаем блоки уровня
	for block_pos in level_data.diggable_blocks:
		create_block(block_pos, true)

	for block_pos in level_data.indestructible_blocks:
		create_block(block_pos, false)

	# Создаем предметы
	if level_data.has("items"):
		for item_info in level_data.items:
			create_item(item_info.grid_pos, item_info.type)

	# Создаем зомби
	if level_data.has("zombies"):
		for zombie_info in level_data.zombies:
			create_zombie(zombie_info.start_grid_pos, zombie_info.patrol_range)

	# Создаем выход
	var exit_point = get_node_or_null("ExitPoint")
	if exit_point:
		exit_area = ColorRect.new()
		exit_area.size = Vector2(TILE_SIZE, TILE_SIZE)
		exit_area.color = Color.GREEN
		exit_area.position = exit_point.global_position - Vector2(TILE_SIZE/2, TILE_SIZE/2)
		exit_area.name = "ExitArea"
		exit_area.add_to_group("level_element")
		add_child(exit_area)
	else:
		push_error("ExitPoint marker not found!")

func create_block(grid_pos: Vector2i, diggable: bool = true):
	if not block_template:
		push_error("Cannot create block: BlockTemplate is null")
		return
	
	var block = block_template.duplicate()
	block.visible = true
	block.position = Vector2(grid_pos.x * TILE_SIZE + TILE_SIZE/2, grid_pos.y * TILE_SIZE + TILE_SIZE/2)
	
	var block_name = "DiggableTile_" if diggable else "SolidTile_"
	block_name += str(grid_pos.x) + "_" + str(grid_pos.y)
	block.name = block_name
	
	# Настраиваем цвет блока
	var color_rect = block.get_node("ColorRect")
	if color_rect:
		color_rect.color = Color(0.392157, 0.196078, 0, 1) if diggable else Color(0.196078, 0.196078, 0.196078, 1)
	
	# Добавляем в группы
	block.add_to_group("level_element")
	if diggable:
		block.add_to_group("diggable")
	else:
		block.add_to_group("indestructible")
	
	add_child(block)
	return block

func create_item(grid_pos: Vector2i, item_type: Item):
	var item_node = ColorRect.new()
	item_node.size = Vector2(TILE_SIZE / 2, TILE_SIZE / 2)
	item_node.position = Vector2(grid_pos.x * TILE_SIZE + TILE_SIZE / 4, grid_pos.y * TILE_SIZE + TILE_SIZE / 4)
	item_node.name = "Item_" + Item.keys()[item_type] + "_" + str(grid_pos.x) + "_" + str(grid_pos.y)
	item_node.add_to_group("level_element")
	item_node.add_to_group("collectible_item")
	item_node.set_meta("item_type", item_type)

	match item_type:
		Item.PLASMA_GRENADE:
			item_node.color = Color.ORANGE_RED
	add_child(item_node)

func create_zombie(grid_pos: Vector2i, patrol_range_val: float):
	var zombie_instance = ZombieScene.instantiate()
	
	# Используем маркеры для спавна зомби, если они есть
	var spawn_point1 = get_node_or_null("ZombieSpawnPoint1")
	var spawn_point2 = get_node_or_null("ZombieSpawnPoint2")
	
	if spawn_point1 and grid_pos.x < 8:
		zombie_instance.global_position = spawn_point1.global_position
	elif spawn_point2 and grid_pos.x >= 8:
		zombie_instance.global_position = spawn_point2.global_position
	else:
		zombie_instance.global_position = Vector2(grid_pos.x * TILE_SIZE + TILE_SIZE / 2, grid_pos.y * TILE_SIZE)
	
	zombie_instance.patrol_range = patrol_range_val # Set patrol range from level data
	zombie_instance.name = "Zombie_" + str(grid_pos.x) + "_" + str(grid_pos.y)
	zombie_instance.add_to_group("level_element")
	add_child(zombie_instance)

func use_plasma_grenade(grid_target: Vector2i):
	if player_inventory[Item.PLASMA_GRENADE] > 0:
		player_inventory[Item.PLASMA_GRENADE] -= 1
		var explosion_radius_tiles = 1 # Grenade affects a 3x3 grid (target + 1 tile around)
		for x_offset in range(-explosion_radius_tiles, explosion_radius_tiles + 1):
			for y_offset in range(-explosion_radius_tiles, explosion_radius_tiles + 1):
				var current_grid_pos = grid_target + Vector2i(x_offset, y_offset)
				
				# Damage/destroy blocks
				var diggable_tile_name = "DiggableTile_" + str(current_grid_pos.x) + "_" + str(current_grid_pos.y)
				var solid_tile_name = "SolidTile_" + str(current_grid_pos.x) + "_" + str(current_grid_pos.y)
				var tile_to_remove = get_node_or_null(diggable_tile_name)
				if tile_to_remove:
					tile_to_remove.queue_free()
				else:
					tile_to_remove = get_node_or_null(solid_tile_name)
					if tile_to_remove and tile_to_remove.is_in_group("indestructible"):
						tile_to_remove.queue_free()
				
				# Damage zombies in explosion radius
				var target_world_pos = Vector2(current_grid_pos.x * TILE_SIZE + TILE_SIZE/2, current_grid_pos.y * TILE_SIZE + TILE_SIZE/2)
				for enemy in get_tree().get_nodes_in_group("enemies"):
					if enemy.has_method("hit_by_explosion"):
						# Check if enemy is within the blast of this specific grid cell of the explosion
						if enemy.global_position.distance_to(target_world_pos) < TILE_SIZE: # Adjust radius as needed
							enemy.hit_by_explosion(50) # Grenade deals 50 damage
	else:
		pass

# Новый метод для обработки перетаскивания (drag) для копания при свайпе
func handle_drag(position: Vector2):
	# Проверяем, что мы в режиме перетаскивания
	is_dragging = true
	# Пытаемся копать в текущей позиции
	try_dig_at_position(position)

func try_dig_at_position(pos: Vector2):
	var grid_x = floor(pos.x / TILE_SIZE)
	var grid_y = floor(pos.y / TILE_SIZE)
	var grid_pos = Vector2i(int(grid_x), int(grid_y))
	
	# Проверяем, не копали ли мы уже в этой позиции (для свайпа)
	if grid_pos == last_dug_position:
		return false
	
	last_dug_position = grid_pos
	
	var tile_name = "DiggableTile_" + str(grid_pos.x) + "_" + str(grid_pos.y)
	var tile_to_remove = get_node_or_null(tile_name)
	if tile_to_remove and tile_to_remove.is_in_group("diggable"):
		tile_to_remove.queue_free()
		return true
	else:
		return false

func _input(event):
	# Используем более надежный метод определения мобильной платформы
	var is_mobile = OS.get_name() == "Android" or OS.get_name() == "iOS" or OS.has_feature("mobile")
	
	# Обработка касаний для мобильных устройств
	if is_mobile:
		if event is InputEventScreenTouch:
			if event.pressed:
				# Начало касания
				is_dragging = true
				last_dug_position = Vector2i(-1, -1)
				try_dig_at_position(event.position)
			else:
				# Конец касания
				is_dragging = false
		
		elif event is InputEventScreenDrag and is_dragging:
			# Свайп - копаем по пути движения пальца
			try_dig_at_position(event.position)
	
	# Обработка мыши для ПК
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				# Начало клика
				is_dragging = true
				last_dug_position = Vector2i(-1, -1)
				try_dig_at_position(event.position)
			else:
				# Конец клика
				is_dragging = false
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var mouse_pos = get_global_mouse_position()
			var grid_x = floor(mouse_pos.x / TILE_SIZE)
			var grid_y = floor(mouse_pos.y / TILE_SIZE)
			use_plasma_grenade(Vector2i(int(grid_x), int(grid_y)))
	
	elif event is InputEventMouseMotion and is_dragging:
		# Перемещение мыши с зажатой кнопкой - копаем по пути движения
		try_dig_at_position(event.position)
	
	elif event is InputEventKey:
		if event.pressed and not event.is_echo():
			if event.keycode == KEY_R:
				restart_level()
			elif event.keycode == KEY_H:
				# Использование подсказки по нажатию клавиши H
				use_hint()

func _physics_process(delta):
	# Проверяем сбор предметов
	if player:
		var player_rect = Rect2(player.global_position - Vector2(20, 30), Vector2(40, 60))
		
		for item_node in get_tree().get_nodes_in_group("collectible_item"):
			var item_rect = Rect2(item_node.position, item_node.size)
			if player_rect.intersects(item_rect):
				var item_type = item_node.get_meta("item_type")
				player_inventory[item_type] += 1
				item_node.queue_free()

	# Проверяем достижение выхода
	if player and exit_area:
		var player_rect = Rect2(player.global_position - Vector2(20, 30), Vector2(40, 60))
		var exit_rect = Rect2(exit_area.global_position, exit_area.size)
		
		if player_rect.intersects(exit_rect):
			# Переход на следующий уровень или перезапуск текущего
			player_inventory[Item.PLASMA_GRENADE] = 0 
			get_tree().reload_current_scene()

extends Node2D

const MAX_ACTIVE_ENEMIES := 6

@onready var enemy_scene = preload("res://Scenes/Enemy.tscn")
@onready var enemy_container = get_parent().get_node("Enemy")
@onready var tilemap = get_parent().get_node("Map/Cave Map")

var allowed_rows: Array = []

func _ready() -> void:
	allowed_rows = MapSpawnPoints.build_allowed_rows(MapSpawnPoints.SAFE_TILE_POSITIONS)

	var active_healing_tiles := _get_active_healing_tiles()
	if not active_healing_tiles.is_empty():
		allowed_rows = allowed_rows.filter(func(row): return not active_healing_tiles.has(row[0]))

func _get_active_healing_tiles() -> Array:
	var healing_spawner := get_parent().get_node_or_null("Map/HealingSpawner")
	if healing_spawner != null and healing_spawner.has_method("get_active_tile_positions"):
		return healing_spawner.call("get_active_tile_positions")
	return []

func _on_timer_timeout() -> void:
	try_spawn()

func remaining_allowed_rows() -> Array:
	var remaining_allowed_rows = []
	for allowed_row in allowed_rows:
		var empty = false
		var mobs = allowed_row[1]
		for mob in mobs:
			if mob == "":
				empty = true
		if empty == true:
			remaining_allowed_rows.append(allowed_row)
	return remaining_allowed_rows
		
func try_spawn():
	if _active_enemy_count() >= MAX_ACTIVE_ENEMIES:
		return
	
	# gets tile position from allowed_tiles randomnly
	#print("Remaining allowed rows: ")
	#print(remaining_allowed_rows().size())
	if remaining_allowed_rows().size() > 0:
		var tile_pos = remaining_allowed_rows().pick_random()[0]
		var global_pos = MapSpawnPoints.tile_to_global(tilemap, tile_pos)
		if is_position_free(tile_pos):
			spawn_enemy(global_pos, tile_pos)
			return

func is_position_free(tile_pos: Vector2i) -> bool:
	for allowed_row in allowed_rows:
		if allowed_row[0] == tile_pos:
			for i in range(1,allowed_row.size(),1):
				#print(allowed_row)
				if allowed_row[i][0] == "":
					allowed_row[i][0] = "filled"
					return true
	return false		
	
func spawn_enemy(spawn_position: Vector2, tile_pos: Vector2i) -> void:
	var enemy_root := enemy_scene.instantiate()
	enemy_root.global_position = spawn_position
	enemy_container.add_child(enemy_root)
	
	var enemy_body = enemy_root.get_node("CharacterBody2D")
	enemy_body.died.connect(_on_enemy_died.bind(tile_pos, enemy_root))

func _on_enemy_died(tile_pos: Vector2i, enemy_root: Node) -> void:
	for allowed_row in allowed_rows:
		if allowed_row[0] == tile_pos:
			allowed_row[1][0] = ""
			break
	
	if is_instance_valid(enemy_root):
		enemy_root.call_deferred("queue_free")

func _active_enemy_count() -> int:
	var count := 0
	for child in enemy_container.get_children():
		if child.name == "Enemy":
			count += 1
	return count

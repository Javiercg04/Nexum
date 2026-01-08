extends Node3D
class_name Spawner

signal finished
signal get_points

@export var timer: Timer
@export var path: Path3D = null
@export var spawn_radius: float = 2.0

var local_enemies_count: int = 0

var max_spawn_budget: int
var current_spawn_budget: int

var tries: int = 0
const MAX_TRIES: int = 2
var inactive: bool = false

var player : Player = null

func _ready() -> void:
	timer.wait_time = GameData.get_current_round_data().spawn_delay
	timer.timeout.connect(spawn_enemy)
	timer.start()
	
	max_spawn_budget = ceil(GameData.get_current_budget() / 4)
	local_enemies_count = 0
	current_spawn_budget = max_spawn_budget

func setup():
	timer.wait_time = GameData.get_current_round_data().spawn_delay
	timer.timeout.connect(spawn_enemy)
	timer.start()
	
	max_spawn_budget = ceil(GameData.get_current_budget() / 4)
	
	local_enemies_count = 0
	current_spawn_budget = max_spawn_budget
	
	inactive = false
	tries = 0

func spawn_enemy():
	
	if inactive:
		if local_enemies_count == 0:
			timer.stop()
			finished.emit()
		return
	
	if not is_inside_tree() || not GameData.can_spawn(local_enemies_count):
		return
	
	var spawn_table = GameData.get_current_round_data().spawn_table
	var enemy_data: EnemySpawnEntry = spawn_table.get_random_enemy()
	
	while enemy_data.spawn_cost > current_spawn_budget and tries < MAX_TRIES:
		enemy_data = spawn_table.get_random_enemy()
		tries += 1
	
	if tries >= MAX_TRIES:
		finalize_spawner()
		return
	
	tries = 0
	
	if path and enemy_data.enemy.type == "path":
		_spawn_path_enemy(enemy_data)
	else:
		_spawn_ground_enemy(enemy_data)
		
func _spawn_ground_enemy(data: EnemySpawnEntry):
	var enemy_node = _setup_enemy(data)
	
	var pos = get_spawn_position()
	if pos:
		get_tree().current_scene.add_child.call_deferred(enemy_node)
		enemy_node.global_position = pos

func _spawn_path_enemy(data: EnemySpawnEntry):
	var enemy_node = data.enemy.scene.instantiate()
	_setup_enemy(data)
	
	var path_follow = EnemyPathFollow.new()
	path_follow.enemy = enemy_node
	
	path.add_child(path_follow)
	path_follow.add_child(enemy_node)
	
func _setup_enemy(data: EnemySpawnEntry):
	var node: Enemy = data.enemy.scene.instantiate()
	node.setup_enemy(data)
	
	if node.has_signal("died"):
		node.died.connect(_on_enemy_died)
	if node.has_signal("despawned"):
		node.despawned.connect(_on_enemy_despawned)
	
	if "player_target" in node and not null:
		node.player_target = player
		
	current_spawn_budget -= data.spawn_cost
	
	if current_spawn_budget == 0:
		finalize_spawner()
	
	local_enemies_count += 1
	GameData.current_enemies += 1
	
	return node

func finalize_spawner():
	inactive = true
	
func get_spawn_position():
	var offset_x = randf_range(-spawn_radius, spawn_radius)
	var offset_z = randf_range(-spawn_radius, spawn_radius)

	var pos_random =  global_position + Vector3(offset_x, 0, offset_z)
	var nav_map = get_world_3d().navigation_map
	var pos_navegable = NavigationServer3D.map_get_closest_point(nav_map,pos_random)
	
	pos_navegable.y = 0.0
	
	if pos_navegable == Vector3.ZERO:
		return
	
	return pos_navegable

func _on_enemy_died(points: int):
	local_enemies_count -= 1
	GameData.current_enemies -= 1
	get_points.emit(points)
	
func _on_enemy_despawned():
	local_enemies_count -= 1
	GameData.current_enemies -= 1

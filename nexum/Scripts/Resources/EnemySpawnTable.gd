extends Resource
class_name EnemySpawnTable

@export var entries: Array[EnemySpawnEntry] = []
@export var pathFollowEntries: Array[EnemySpawnEntry] = []

func get_random_enemy() -> EnemyData:
	var total_weight = 0
	for e in entries: total_weight += e.weight
	var roll = randi_range(1, total_weight)
	var cursor = 0
	for e in entries:
		cursor += e.weight
		if roll <= cursor: return e.enemy
	return null

func get_random_pathfollow_enemy() -> EnemyData:
	var total_weight = 0
	for e in pathFollowEntries: total_weight += e.weight
	var roll = randi_range(1, total_weight)
	var cursor = 0
	for e in pathFollowEntries:
		cursor += e.weight
		if roll <= cursor: return e.enemy
	return null

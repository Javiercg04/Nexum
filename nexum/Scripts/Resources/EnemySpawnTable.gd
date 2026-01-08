extends Resource
class_name EnemySpawnTable

@export var entries: Array[EnemySpawnEntry] = []

func get_random_enemy() -> EnemySpawnEntry:
	var total_weight = 0
	for e in entries: total_weight += e.weight
	var roll = randi_range(1, total_weight)
	var cursor = 0
	for e in entries:
		cursor += e.weight
		if roll <= cursor: return e
	return null

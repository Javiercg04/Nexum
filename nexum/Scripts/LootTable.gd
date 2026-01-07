# LootTable.gd
extends LootEntry
class_name LootTable

@export var entries: Array[LootEntry] = []

func get_scene() -> PackedScene:
	if entries.is_empty():
		return null
		
	var total_weight = 0
	for entry in entries:
		total_weight += entry.weight
	
	var roll = randi_range(1, total_weight)
	var cursor = 0
	
	for entry in entries:
		cursor += entry.weight
		if roll <= cursor:
			# Si la entrada es un Item, devolverá la escena.
			# Si la entrada es OTRA Tabla, llamará a su propio get_scene() recursivamente.
			return entry.get_scene()
	
	return null

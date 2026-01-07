# LootEntry.gd
extends Resource
class_name LootEntry

@export var weight: int = 10
@export var item: LootItem

# Esta función será sobreescrita por los hijos
func get_scene() -> PackedScene:
	return null

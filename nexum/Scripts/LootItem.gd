#LootItem.gd
extends Resource
class_name LootItem

@export var item_name: String
@export var scene: PackedScene

func get_scene() -> PackedScene:
	return scene

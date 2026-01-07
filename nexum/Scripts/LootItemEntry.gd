# LootItemEntry.gd
extends LootEntry
class_name LootItemEntry

@export var item: LootItem

func get_scene() -> PackedScene:
	return item.scene if item else null

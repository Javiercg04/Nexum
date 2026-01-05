extends Node3D
class_name EnemyFactory

@export var zombie_scene: PackedScene
@export var demon_scene: PackedScene

func select_enemy(enemie: String) -> Node3D:
	match enemie:
		"zombie":
				return zombie_scene.instantiate()
		"demon":
				return demon_scene.instantiate()
		_: 
				return null

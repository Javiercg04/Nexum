extends Node3D
class_name Health

@export var max_health: float = 100.0
var current_health: float
@onready var bar = $Sprite3D/SubViewport/Panel/ProgressBar

func _ready() -> void:
	bar.max_value = max_health
	bar.value = max_health
	current_health = max_health


func take_damage(damage: float):
	current_health -= damage
	
	create_tween().tween_property(bar,"value",current_health,0.3)
	
	if current_health <= 0:
		var parent = get_parent()
		if parent.has_method("die"):
			parent.die()
	
func heal(healing: float):
	current_health = min(current_health + healing, max_health)
	
	create_tween().tween_property(bar, "value", current_health, 0.3)
	
	

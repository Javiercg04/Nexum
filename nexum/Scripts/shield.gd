extends Node3D
class_name Shield

@export var max_shield: float = 100.0
var current_shield: float
@onready var bar = $Sprite3D/SubViewport/Panel/ProgressBar

func _ready() -> void:
	bar.max_value = max_shield
	bar.value = 0
	current_shield = 0


func take_damage(damage: float):
	current_shield -= damage
	
	create_tween().tween_property(bar,"value",current_shield,0.3)
	
	
func grant_shield(shield: float):
	current_shield = min(current_shield + shield, max_shield)
	
	create_tween().tween_property(bar, "value", current_shield, 0.3)
	
	

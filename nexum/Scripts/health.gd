extends Node3D
class_name Health

@export var max_health: float = 100.0
var current_health: float
@onready var bar = $Sprite3D/SubViewport/Panel/ProgressBar
@export var entity: CharacterBody3D
var _is_dead: bool = false

func _ready() -> void:
	bar.max_value = max_health
	bar.value = max_health
	current_health = max_health

func setup(health: float):
	max_health = health
	current_health = health
	if bar:
		bar.value = health
		bar.max_value = health
	_is_dead = false
	
func take_damage(damage: float):
	if _is_dead:
		return
		
	current_health -= damage
	
	create_tween().tween_property(bar,"value",current_health,0.3)
	
	if current_health <= 0:
		_is_dead = true
		if entity.has_method("die"):
			entity.die()
	
func heal(healing: float):
	current_health = min(current_health + healing, max_health)
	
	create_tween().tween_property(bar, "value", current_health, 0.3)
	
	

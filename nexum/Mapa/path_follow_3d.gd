extends PathFollow3D

@onready var speed: float = 5.0

func _process(delta: float) -> void:
	progress += speed*delta

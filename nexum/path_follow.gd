extends PathFollow3D
class_name EnemyPathFollow

var enemy: Enemy

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var current_progress = progress
	progress += enemy.speed * delta
	
	if current_progress >= progress:
		enemy.despawned.emit()
		queue_free()

extends Enemy
signal despawned

@onready var sound = $Fly
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sound.bus = "Sounds"
	sound.stream.loop = true
	sound.play()


func _on_area_3d_area_entered(area: Area3D) -> void:
	var player = area.get_parent()
	if player.has_method("take_damage"):
		player.take_damage(strength)

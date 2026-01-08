extends Node3D

@onready var player = $Player
# @onready var zombie = $Zombie
# @onready var demon = $Demon2
@onready var spawner = $Spawner
@onready var spawner2 = $Spawner2


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
#	zombie.player_target = player
# 	demon.player_target = player
	spawner.player = player
	#spawner2.player = player
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float):
	var ruta = $CaminoGoeling
	for path_follow : PathFollow3D in ruta.get_children():
		var progress = path_follow.progress
		path_follow.progress += 5 * delta
		
		if progress >= path_follow.progress:
			for enemy in path_follow.get_children():
				enemy.queue_free()
			path_follow.queue_free()

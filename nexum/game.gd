extends Node3D

@export var player: Player
@onready var spawners = $Spawners
@export var hud: HUD

var spawner_finished: int = 0

func _ready() -> void:
	
	GameData.reset()
	
	for spawner in spawners.get_children():
		spawner.player = player
		spawner.finished.connect(_on_spawner_finished)
		spawner.get_points.connect(_on_get_points)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_spawner_finished():
	spawner_finished += 1
	if spawner_finished >= spawners.get_children().size():
		spawner_finished = 0
		_on_round_finished()

func _on_round_finished():
	GameData.next_round()
	await get_tree().create_timer(5.0).timeout
	for spawner in spawners.get_children():
		spawner.setup()

func _on_get_points(points:int):
	hud.add_points(points)

func get_points() -> int:
	return hud.score

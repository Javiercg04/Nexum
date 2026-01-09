extends Node3D

@export var player: Player
@onready var spawners = $Spawners
@export var hud: HUD

var spawner_finished: int = 0

func _ready() -> void:
	Achievements.on_game_started() 
	
	await get_tree().create_timer(5.0).timeout
	print("timeout")
	
	GameData.reset()
	
	if player.has_signal("died"):
		player.died.connect(_on_player_died)
	
	for spawner in spawners.get_children():
		spawner.player = player
		spawner.finished.connect(_on_spawner_finished)
		spawner.get_points.connect(_on_get_points)
		spawner.start()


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
		spawner.start()
	_update_rounds_text()

func _on_get_points(points:int):
	if hud:
		hud.on_enemy_killed(points)

func _update_rounds_text():
	hud.update_round_label()

func _on_player_died():
	hud.show_game_over()
	
func get_points() -> int:
	return hud.score

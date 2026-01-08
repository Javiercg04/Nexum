extends Node
class_name HUD

@export var label: Label
@export var game_over_label: RichTextLabel
@export var round_label: Label
@export var pause_label: RichTextLabel


var score: int = 0
var game_over: bool = false

func _ready():
	reset()

func add_points(points: int):
	score += points
	update_points()
	Achievements.on_score_changed(score) 

func update_points():
	if label:
		label.text = str(score)
		
		label.pivot_offset = label.size / 2
		var tween = create_tween()
		# Aumentamos tamaño en 0.1s
		tween.tween_property(label, "scale", Vector2(1.5, 1.5), 0.1).set_trans(Tween.TRANS_BACK)
		# Cambia a rojo durante 0.1s
		tween.parallel().tween_property(label, "modulate", Color.RED, 0.1)
		# Volvemos al estilo inicial
		tween.tween_property(label, "scale", Vector2(1.0, 1.0), 0.1)
		tween.parallel().tween_property(label, "modulate", Color.WHITE, 0.1)

func show_game_over():
	await  get_tree().create_timer(2.0).timeout
	if game_over_label:
		if label:
			label.visible = false
		if round_label:
			round_label.visible = false
		$HBoxContainer/TextureRect.visible = false
		game_over_label.bbcode_enabled = true
		game_over_label.text = "[center][img]res://game_over.png[/img][/center]"
		
		game_over_label.custom_minimum_size = Vector2(600, 400)
		
		game_over_label.scale = Vector2.ZERO 
		game_over_label.pivot_offset = game_over_label.size / 2
		game_over_label.visible = true
		
		var tween = create_tween()
		tween.tween_property(game_over_label,"scale", Vector2(1, 1), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		game_over = true

func _input(event):
	if event.is_action_pressed("Enter"):
		if game_over:
			get_tree().paused = false
			GameData.reset()
			Engine.time_scale = 1.0
			get_tree().change_scene_to_file("res://MainMenu.tscn")

func update_round_label():
	if round_label:
			round_label.text = "ROUND " + str(GameData.current_round)
			round_label.pivot_offset = round_label.size / 2
			
			var tween = create_tween()
			tween.tween_property(round_label, "scale", Vector2(1.5, 1.5), 0.1).set_trans(Tween.TRANS_BACK)
			tween.parallel().tween_property(round_label,"modulate",Color.GREEN,0.6)
			tween.tween_property(round_label,"scale",Vector2(1.0,1.0),0.1)
			tween.tween_property(round_label,"modulate",Color.WHITE,0.1)
			
			Achievements.on_round_changed(GameData.current_round)
func reset():
	if game_over_label:
		game_over_label.visible = false
		game_over_label.pivot_offset = game_over_label.size / 2
	
	if round_label: 
		var manager = get_tree().get_first_node_in_group("Tutorial")
		if not manager: 
			round_label.visible = true
			round_label.text = "ROUND " + str(GameData.current_round)
			round_label.pivot_offset = round_label.size / 2


	if label:
		label.visible = true
		label.text = "0"
		label.pivot_offset = label.size / 2

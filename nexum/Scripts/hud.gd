extends Node
class_name HUD

@export var label: Label

var score: int = 0

func _ready():
	reset()
	
func add_points(points: int):
	score += points
	update_points()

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

func reset():
	if label:
		label.text = "0"
		label.pivot_offset = label.size / 2

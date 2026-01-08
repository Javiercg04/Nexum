extends CanvasLayer
class_name Pause_Menu

@onready var pause_menu = $VBoxContainer

func _ready() -> void:
	pause_menu.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		_on_pause_button_pressed()

func _on_pause_button_pressed() -> void:
	var pause_state = !get_tree().paused
	get_tree().paused = pause_state
	pause_menu.visible = pause_state
	#if pause_state:
		#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	#else:
		#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_reboot_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://MainMenu.tscn")

func _on_continue_pressed() -> void:
	_on_pause_button_pressed()

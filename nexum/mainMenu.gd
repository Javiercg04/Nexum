extends Control

@onready var music: AudioStreamPlayer2D = $Music
@onready var jugar_button: Button = $Buttons/Play
@onready var tutorial_button: Button = $Buttons/Tutorial
@onready var logros_button: Button = $Buttons/Achievements
@onready var sound_button: Button = $Buttons/Sound
@onready var setting_button: Button = $Buttons/Settings

func _ready() -> void:

	MusicManager.play_music()

	jugar_button.pressed.connect(_on_jugar_pressed)
	tutorial_button.pressed.connect(_on_tutorial_pressed)
	logros_button.pressed.connect(_on_logros_pressed)
	setting_button.pressed.connect(_on_settings_pressed)
	sound_button.pressed.connect(_on_sound_pressed)

func _on_jugar_pressed() -> void:
	get_tree().change_scene_to_file("res://Mapa/Mapa_Rework.tscn")

func _on_tutorial_pressed() -> void:
	get_tree().change_scene_to_file("res://Tutorial/nivel_tutorial.tscn")

func _on_logros_pressed() -> void:
	get_tree().change_scene_to_file("res://Achievements.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://Controles.tscn")

func _on_sound_pressed() -> void:
	get_tree().change_scene_to_file("res://SoundSettings.tscn")

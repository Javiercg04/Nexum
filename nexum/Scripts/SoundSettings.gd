extends Control

@onready var music_slider: HSlider = $Panel/VBoxContainer/MusicSlider
@onready var music_mute: CheckBox = $Panel/VBoxContainer/MusicMuteCheck

@onready var sfx_slider: HSlider = $Panel/VBoxContainer/SoundSlider
@onready var sfx_mute: CheckBox = $Panel/VBoxContainer/SoundMuteCheck

@onready var back_button: Button = $Panel/VBoxContainer/BackButton


func _ready() -> void:
	music_slider.min_value = 0.0
	music_slider.max_value = 1.0
	music_slider.step = 0.01

	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.01

	music_slider.value = MusicManager.get_music_volume_linear()
	music_mute.button_pressed = MusicManager.is_music_muted()

	sfx_slider.value = MusicManager.get_sfx_volume_linear()
	sfx_mute.button_pressed = MusicManager.is_sfx_muted()

	music_slider.value_changed.connect(_on_music_slider_changed)
	music_mute.toggled.connect(_on_music_mute_toggled)

	sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	sfx_mute.toggled.connect(_on_sfx_mute_toggled)

	back_button.pressed.connect(_on_back_pressed)


func _on_music_slider_changed(v: float) -> void:
	MusicManager.set_music_volume_linear(v)
	
	if v > 0.0 and MusicManager.is_music_muted():
		MusicManager.set_music_muted(false)
		music_mute.button_pressed = false


func _on_music_mute_toggled(on: bool) -> void:
	MusicManager.set_music_muted(on)


func _on_sfx_slider_changed(v: float) -> void:
	MusicManager.set_sfx_volume_linear(v)

	if v > 0.0 and MusicManager.is_sfx_muted():
		MusicManager.set_sfx_muted(false)
		sfx_mute.button_pressed = false


func _on_sfx_mute_toggled(on: bool) -> void:
	MusicManager.set_sfx_muted(on)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu.tscn")

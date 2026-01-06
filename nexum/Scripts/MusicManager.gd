extends Node

const MENU_MUSIC: AudioStream = preload("res://Sounds/Music.mp3")

var music_bus: String = "Music"
var sounds_bus: String = "Sounds"

var player: AudioStreamPlayer


func _ready() -> void:
	AudioServer.get_bus_index(music_bus)
	AudioServer.get_bus_index(sounds_bus)

	player = AudioStreamPlayer.new()
	player.bus = music_bus
	player.stream = MENU_MUSIC
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.autoplay = false
	add_child(player)

	play_music()


func play_music() -> void:
	if player.stream and not player.playing:
		player.play()


func stop_music() -> void:
	if player.playing:
		player.stop()


func set_music_volume_linear(v: float) -> void:
	_set_bus_volume_linear(music_bus, v)

func get_music_volume_linear() -> float:
	return _get_bus_volume_linear(music_bus)

func set_music_muted(muted: bool) -> void:
	_set_bus_muted(music_bus, muted)

func is_music_muted() -> bool:
	return _is_bus_muted(music_bus)


func set_sfx_volume_linear(v: float) -> void:
	_set_bus_volume_linear(sounds_bus, v)

func get_sfx_volume_linear() -> float:
	return _get_bus_volume_linear(sounds_bus)

func set_sfx_muted(muted: bool) -> void:
	_set_bus_muted(sounds_bus, muted)

func is_sfx_muted() -> bool:
	return _is_bus_muted(sounds_bus)


func _set_bus_volume_linear(bus_name: String, v: float) -> void:
	v = clamp(v, 0.0, 1.0)
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return

	var db := linear_to_db(max(v, 0.0001))
	AudioServer.set_bus_volume_db(idx, db)


func _get_bus_volume_linear(bus_name: String) -> float:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return 1.0

	var db := AudioServer.get_bus_volume_db(idx)
	return db_to_linear(db)


func _set_bus_muted(bus_name: String, muted: bool) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, muted)


func _is_bus_muted(bus_name: String) -> bool:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return false
	return AudioServer.is_bus_mute(idx)

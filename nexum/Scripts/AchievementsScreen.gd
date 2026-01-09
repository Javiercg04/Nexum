extends Control

@onready var list: VBoxContainer = $Panel/VBox/Scroll/List
@onready var back_button: Button = $Panel/VBox/Buttons/Back

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	_refresh()

	Achievements.achievement_unlocked.connect(func(_id: String): _refresh())

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu.tscn")

func _refresh() -> void:
	# Clear previous
	for c in list.get_children():
		c.queue_free()

	for a in Achievements.get_all():
		list.add_child(_make_row(a))

func _make_row(a: Dictionary) -> Control:
	var unlocked: bool = bool(a.get("unlocked", false))
	var icon_path: String = str(a.get("icon_unlocked" if unlocked else "icon_locked", "res://icon.svg"))

	var row := PanelContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.custom_minimum_size = Vector2(0, 80)

	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(h)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(64, 64)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	if not unlocked:
		# Greyed out for locked
		icon.modulate = Color(1, 1, 1, 0.35)
	h.add_child(icon)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)

	var title := Label.new()
	title.text = str(a.get("title", ""))
	title.add_theme_font_size_override("font_size", 18)
	v.add_child(title)

	var desc := Label.new()
	desc.text = str(a.get("description", ""))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 14)
	v.add_child(desc)

	var status := Label.new()
	status.text = "Desbloqueado" if unlocked else "Bloqueado"
	status.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_RIGHT
	status.custom_minimum_size = Vector2(130, 0)
	status.modulate = Color(0.7, 1.0, 0.7) if unlocked else Color(1.0, 0.7, 0.7)
	h.add_child(status)

	return row

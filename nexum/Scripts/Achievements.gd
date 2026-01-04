extends Node

signal achievement_unlocked(id: String)

const CONFIG_PATH := "user://achievements.cfg"
const SECTION := "unlocked"

const DEFAULT_ICON_UNLOCKED := "res://Unlocked.png"
const DEFAULT_ICON_LOCKED := "res://Locked.png"

const ACHIEVEMENTS := {
	"first_game": {
		"title": "Te lo regalo",
		"description": "Juega una partida por primera vez",
		"icon_unlocked": DEFAULT_ICON_UNLOCKED,
		"icon_locked": DEFAULT_ICON_LOCKED,
	},
	"killer": {
		"title": "Tirador",
		"description": "Mata 50 zombies",
		"icon_unlocked": DEFAULT_ICON_UNLOCKED,
		"icon_locked": DEFAULT_ICON_LOCKED,
	}
}

var _unlocked: Dictionary = {}
var _toast_layer: CanvasLayer

func _ready() -> void:
	_load_state()
	_ensure_toast_layer()

func is_unlocked(id: String) -> bool:
	return bool(_unlocked.get(id, false))

func unlock(id: String) -> void:
	if not ACHIEVEMENTS.has(id):
		push_warning("Unknown achievement id: %s" % id)
		return
	if is_unlocked(id):
		return

	_unlocked[id] = true
	_save_state()
	achievement_unlocked.emit(id)
	_show_toast(id)

func get_all() -> Array:
	var out: Array = []
	for id in ACHIEVEMENTS.keys():
		var defn: Dictionary = ACHIEVEMENTS[id]
		out.append({
			"id": id,
			"title": str(defn.get("title", id)),
			"description": str(defn.get("description", "")),
			"unlocked": is_unlocked(id),
			"icon_unlocked": str(defn.get("icon_unlocked", DEFAULT_ICON_UNLOCKED)),
			"icon_locked": str(defn.get("icon_locked", DEFAULT_ICON_LOCKED)),
		})
	return out

func get_icon_path(id: String, unlocked: bool) -> String:
	if not ACHIEVEMENTS.has(id):
		return DEFAULT_ICON_UNLOCKED if unlocked else DEFAULT_ICON_LOCKED
	var defn: Dictionary = ACHIEVEMENTS[id]
	return str(defn.get("icon_unlocked" if unlocked else "icon_locked", DEFAULT_ICON_UNLOCKED if unlocked else DEFAULT_ICON_LOCKED))

# ----------------- Persistence -----------------

func _load_state() -> void:
	_unlocked.clear()
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	for id in ACHIEVEMENTS.keys():
		_unlocked[id] = bool(cfg.get_value(SECTION, id, false))

func _save_state() -> void:
	var cfg := ConfigFile.new()
	for id in ACHIEVEMENTS.keys():
		cfg.set_value(SECTION, id, is_unlocked(id))
	cfg.save(CONFIG_PATH)

func _ensure_toast_layer() -> void:
	if _toast_layer and is_instance_valid(_toast_layer):
		return
	_toast_layer = CanvasLayer.new()
	_toast_layer.layer = 100
	add_child(_toast_layer)

func _show_toast(id: String) -> void:
	_ensure_toast_layer()
	var defn: Dictionary = ACHIEVEMENTS.get(id, {})
	var title := str(defn.get("title", id))
	var desc := str(defn.get("description", ""))

	var panel := PanelContainer.new()
	panel.name = "AchievementToast"
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -220
	panel.offset_right = 220
	panel.offset_top = 16
	panel.offset_bottom = 92
	panel.modulate.a = 0.0

	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(h)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(56, 56)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var icon_path := get_icon_path(id, true)
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	h.add_child(icon)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)

	var t := Label.new()
	t.text = "Logro desbloqueado: %s" % title
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_size_override("font_size", 18)
	v.add_child(t)

	var d := Label.new()
	d.text = desc
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.add_theme_font_size_override("font_size", 14)
	v.add_child(d)

	_toast_layer.add_child(panel)

	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.25)
	tween.tween_interval(2.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.25)
	tween.tween_callback(panel.queue_free)

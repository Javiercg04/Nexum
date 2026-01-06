extends Control

const ACTIONS := ["left", "right", "forward", "backward", "jump", "attack", "interact"]

var waiting_action: String = ""

@onready var info_label: Label = $Panel/VBox/Info

var binds: Dictionary = {}    # action -> Label
var buttons: Dictionary = {}  # action -> Button

func _ready() -> void:
	set_process_unhandled_input(true) # <-- CLAVE

	_bind_nodes_if_exist()

	# Cargar binds guardados y refrescar UI
	Keybinds.apply_saved_binds()
	_refresh()

	# Conectar botones de cada fila
	for action in buttons.keys():
		var btn: Button = buttons[action]
		btn.pressed.connect(func(): _start_rebind(action))

	# Conectar Restablecer / Volver (según existan)
	if has_node("Panel/VBox/Buttons/Restablecer"):
		$Panel/VBox/Buttons/Restablecer.pressed.connect(_on_Reset_pressed)
	elif has_node("Panel/VBox/Buttons/Reset"):
		$Panel/VBox/Buttons/Reset.pressed.connect(_on_Reset_pressed)

	if has_node("Panel/VBox/Buttons/Volver"):
		$Panel/VBox/Buttons/Volver.pressed.connect(_on_Back_pressed)
	elif has_node("Panel/VBox/Buttons/Back"):
		$Panel/VBox/Buttons/Back.pressed.connect(_on_Back_pressed)

func _bind_nodes_if_exist() -> void:
	_try_bind_row("left", "RowLeft")
	_try_bind_row("right", "RowRight")
	_try_bind_row("forward", "RowForward")
	_try_bind_row("backward", "RowBackward")

	# OJO: en tu escena es Rowjump (j minúscula)
	_try_bind_row("jump", "RowJump")

	_try_bind_row("attack", "RowAttack")
	_try_bind_row("interact", "RowInteract") # si no existe, se ignora

func _try_bind_row(action: String, row: String) -> void:
	var bind_path := "Panel/VBox/%s/Bind" % row
	var action_path := "Panel/VBox/%s/Action" % row

	if has_node(bind_path):
		binds[action] = get_node(bind_path)
	else:
		# print("No existe Bind:", bind_path)
		pass

	if has_node(action_path):
		buttons[action] = get_node(action_path)
	else:
		# print("No existe Action:", action_path)
		pass

func _unhandled_input(event: InputEvent) -> void:
	if waiting_action == "":
		return

	# Cancelar con ESC
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		waiting_action = ""
		_refresh()
		get_viewport().set_input_as_handled()
		return

	# Tomar la primera tecla presionada
	if event is InputEventKey and event.pressed and not event.echo:
		Keybinds.set_key_for_action(waiting_action, event)
		Keybinds.save_current_binds()
		waiting_action = ""
		_refresh()
		get_viewport().set_input_as_handled()

func _refresh() -> void:
	for a in binds.keys():
		(binds[a] as Label).text = Keybinds.get_key_text(a)

	if waiting_action != "":
		info_label.text = "Presiona una tecla para: %s  (Esc para cancelar)" % waiting_action
	else:
		info_label.text = "Selecciona una acción para cambiar su tecla."

func _start_rebind(action: String) -> void:
	waiting_action = action
	_refresh()

func _on_Reset_pressed() -> void:
	Keybinds.reset_to_defaults()
	_refresh()

func _on_Back_pressed() -> void:
	get_tree().change_scene_to_file("res://MainMenu.tscn")

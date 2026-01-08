extends Node3D

# Definimos los pasos del tutorial
enum Steps {
	MOVE,
	JUMP,
	WEAPONS,
	ENEMIES,
	OBJECTS,
	FINISHED
}

var current_step = Steps.MOVE
@onready var label = $CanvasLayer/PanelContainer/Label
@export var hud: HUD
var key_attack = _get_key("attack")
var key_left =_get_key("left")
var key_right = _get_key("right")
var key_advanced = _get_key("forward")
var key_back = _get_key("backward")
var key_jump = _get_key("jump")
var key_pickup = _get_key("interact")

func _ready() -> void:
	get_tree().paused = true # Congela todo (física, enemigos)
	await get_tree().process_frame
	get_tree().call_group("Objetos_Tutorial","hide")
	label.text = "Bienvenido al entrenamiento. Pulsa ENTER para empezar."
	
	%Zombie.health.setup(1)
	%Demon.health.setup(1)
	
	await get_tree().create_timer(2.0).timeout
	#update_instruction()

func update_instruction() -> void:
	match current_step:
		Steps.MOVE:
			label.text = "Para moverte usa: " + key_left.as_text() + key_advanced.as_text() + key_back.as_text() + key_right.as_text()
		Steps.JUMP:
			label.text = "¡Bien! Ahora pulsa " + key_jump.as_text() + " que te permite saltar"
		Steps.WEAPONS:
			%Node3D.show()
			label.text = "Podemos tener diferentes armas, al principio de la partida tendrémos un cofre que nos permitirá conseguir nuestra primera arma"
			await get_tree().create_timer(2.0).timeout
			label.text = "Observamos que se ha añadido en el inventario dónde podremos ir cambiando entre las armas, con los botones 1,2 y 3"
		Steps.ENEMIES:
			label.text = "Van a aparecer diferentes enemigos a lo largo de las rondas debes estar preparado"
			await get_tree().create_timer(1.0).timeout
			get_tree().paused = true
			label.text = "Los diferentes enemigos son: ZOMBIES"
			%Zombie.show()
			await get_tree().create_timer(2.0).timeout
			label.text = "Los diferentes enemigos son: DEMONS"
			%Demon.show()
			await get_tree().create_timer(2.0).timeout
			label.text = "Estos te perseguiran hasta que consigan darta caza y finalizar tu partida. Se más rápido y acaba con ellos antes"
			await get_tree().create_timer(2.0).timeout
			%Zombie.player_target = %Player
			%Demon.player_target = %Player
			label.text = "El matarlos te dará más puntos lo que te ayudará para conseguir mejores recompensas en los cofres"
			label.text = "Para poder defenderte podrás utilizar " + key_attack.as_text()
			get_tree().paused = false
		Steps.OBJECTS:
			%Apple.global_position = %Zombie.global_position
			%Bottle.global_position = %Demon.global_position
			%Zombie.queue_free()
			%Demon.queue_free()
			%Apple.show()
			%Bottle.show()
			label.text = "Los objetos aparecen al ACABAR a los enemigos"
		Steps.FINISHED:
			label.text = "¡Tutorial completado!"
			await get_tree().create_timer(2.0).timeout
			get_tree().change_scene_to_file("res://Game.tscn")

# Esta función la llamaremos desde fuera cuando el jugador cumpla una tarea
func complete_step(step_completed: int) -> void:
	if current_step == step_completed:
		current_step += 1
		update_instruction()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Enter") and get_tree().paused:
		get_tree().paused = false 
		update_instruction()

	if current_step == Steps.JUMP and event.is_action_pressed("jump"): # o "jump"
		complete_step(Steps.JUMP)
	
	if current_step == Steps.WEAPONS and event.is_action_pressed("interact"):
		complete_step(Steps.WEAPONS)

func _get_key(key: String) -> InputEvent:
	var event = InputMap.action_get_events(key)
	return event[0]

func _on_area_3d_movimiento_body_entered(body: Node3D) -> void:
	# Verificamos si fue el jugador quien entró
	if body.name == "Player" and current_step == Steps.MOVE:
		complete_step(Steps.MOVE)
		# Opcional: Eliminar el área para que no moleste más
		#$TutorialTriggers/Area3D_Movimiento.queue_free()

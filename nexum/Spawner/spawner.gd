extends Node3D

@export var enemigo_scene: PackedScene
@export var enemigo_scene2: PackedScene
@export var radio_spawn: float = 2.0
@export var MAX_ENEMIGOS: int = 20

var primera_escena: bool = true
var objetivo_jugador : Player = null
var contar_enemigos: int = 0



func _ready():
	# Conectamos el timer por código (o hazlo por el editor si prefieres)
	if contar_enemigos < MAX_ENEMIGOS:
		$Timer.timeout.connect(spawnear_enemigo)
		$Timer.start()


func spawnear_enemigo():
	if enemigo_scene == null || not is_inside_tree():
		print("Error")
		return
		# Calculamos un desplazamiento aleatorio en función de un radio aleatorio, modificable por nosotros.
	var offset_x = randf_range(-radio_spawn, radio_spawn)
	var offset_z = randf_range(-radio_spawn, radio_spawn)


	var pos_random =  global_position + Vector3(offset_x, 0, offset_z)
	var nav_map = get_world_3d().navigation_map
	var pos_navegable = NavigationServer3D.map_get_closest_point(nav_map,pos_random)
	pos_navegable.y = 0.0
	if pos_navegable == Vector3.ZERO:
		return
	#Para comprobar si es o no null
	
	var enemigo_a_instanciar: PackedScene
	
	if primera_escena:
		enemigo_a_instanciar = enemigo_scene
		primera_escena = false
	else:
		enemigo_a_instanciar = enemigo_scene2
		primera_escena = true
	
	var nuevo_enemigo = enemigo_a_instanciar.instantiate()
	
	if objetivo_jugador:
		nuevo_enemigo.player_target = objetivo_jugador
	
	
	
	get_parent().add_child(nuevo_enemigo)
	nuevo_enemigo.global_position = pos_navegable
	
	contar_enemigos += 1

func _enemigo_eliminado():
	contar_enemigos -= 1

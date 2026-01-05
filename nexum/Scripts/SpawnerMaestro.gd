extends Node3D
class_name SpawnerMaestro

@export var enemigos: EnemyFactory
@export var goeling: PackedScene 
@export var radio_spawn: float = 2.0
@export var MAX_ENEMIGOS: int = 5
@export var pathfollow: PathFollow3D = null

var primera_escena: bool = true
var objetivo_jugador : Player = null
var contar_vivos: int = 0

#var numero_ronda: int = 0


func _ready() -> void:
	# Conectamos el timer por código (o hazlo por el editor si prefieres)
	$Timer.start()
	$Timer.timeout.connect(spawnear_enemigo)


func spawnear_enemigo():
	#Comprueba si el arbol esta en la escena
	if not is_inside_tree() || not GameData._solicitar_spawn():
		return
	
	#Importante para controlar el número de enemigos 
	if contar_vivos >= MAX_ENEMIGOS:
		return
	
	var type: String
	#Para la alternancia entre enemigos:
	if primera_escena: 
		type = "zombie" 
		primera_escena = false
	else: 
		type = "demon"
		primera_escena = true

	var nuevo_enemigo = enemigos.select_enemy(type)
	
	#var nuevo_enemigo = enemigos.select_enemy(enemigo_por_rondas())
	
	if  goeling == null:
		return
	#var nuevo_enemigo = enemigo_a_instanciar.instantiate()
	var enemigo_path_follow = goeling.instantiate()
	#Si no es null, debemos decirle únicamente a zombies y demons que vayan a por el jugador.
	if objetivo_jugador:
		nuevo_enemigo.player_target = objetivo_jugador
	
	#Obtenemos el padre del nodo para conseguir generarle un hijo
	#Problema que me ha dado si una escena no está bien no encuentra al padre correctamente.
	#if todos_spawneados == false: (Tengo que incluir la creación de los enemigos y el contador de tiempo a eso)
	if get_parent():
		get_parent().add_child(nuevo_enemigo)
		nuevo_enemigo.global_position = _obtener_posicion()
		contar_vivos += 1
	#enemigos_restantes_por_spawnear -= 1
	
	#En este caso debe ser hijo del pathfollow para que siga la ruta
	if pathfollow:
		pathfollow.add_child(enemigo_path_follow)
		enemigo_path_follow.global_position = _obtener_posicion()
		#He decidido no contarlos, para que no solo pueda salir uno.


	nuevo_enemigo.is_die.connect(GameData._enemigo_eliminado)
	nuevo_enemigo.is_die.connect(_enemigo_eliminado)



func _obtener_posicion():
	# Calculamos un desplazamiento aleatorio en función de un radio aleatorio, modificable por nosotros.
	var offset_x = randf_range(-radio_spawn, radio_spawn)
	var offset_z = randf_range(-radio_spawn, radio_spawn)

	#Nos devuelve una posición teniendo en cuenta la posición del spawner y el valor random dado.
	#Mayor problema que nos da es que el spawner no este en la escena.
	var pos_random =  global_position + Vector3(offset_x, 0, offset_z)
	#Obtenemos nuestro mapa para calcular la posición en función de los puntos navegables del mapa.
	#El navigation_map, nos da un RID, de bajo nivel pero que nos permite acceder a recursos de más alto nivel
	#En este caso ayudados por el NavigationServer3d
	var nav_map = get_world_3d().navigation_map
	#Nos permite acceder a las regiones del mapa, es por eso que lo usamos
	#Y la funcionalidad nos permite obtener el punto cercano más cercano posible en la MALLA, al pos_random
	var pos_navegable = NavigationServer3D.map_get_closest_point(nav_map,pos_random)
	
	#Para que la altura este a ras de suelo
	pos_navegable.y = 0.0
	
	if pos_navegable == Vector3.ZERO:
		return
	
	return pos_navegable

func _enemigo_eliminado():
	contar_vivos -= 1
	
#func enemigo_por_rondas() -> String:
	#var prob_zombie= max(100 - (numero_ronda*^10),0) 
	#var prob_demon= clamp(ronda_actual * 8,0,80)
	
	#var total = prob_zombie + proba_demon
	#var porcentaje = randf_range(0,total)
	#if porcentaje < prob_zombie:
		#return  "zombie"
	#else:
		#return "demon"

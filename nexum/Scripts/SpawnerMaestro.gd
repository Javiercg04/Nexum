extends Node3D
class_name SpawnerMaestro

@export var enemy_factory: EnemyFactory
@export var goeling: PackedScene 
@export var spawn_radius: float = 2.0
@export var path: Path3D = null

var local_enemies_count: int = 0

var player : Player = null

func _ready() -> void:
	# Conectamos el timer por código (o hazlo por el editor si prefieres)
	$Timer.start()
	$Timer.timeout.connect(spawn_enemy)


func spawn_enemy():
	#Comprueba si el arbol esta en la escena
	if not is_inside_tree() || not GameData._solicitar_spawn():
		return
	
	#Importante para controlar el número de enemigos 
	if GameData.current_enemies >= GameData.MAX_ENEMIES:
		return
	
	if enemy_factory:
		
		var type: String

		var rand = (randi() % 2)
		if rand == 0:
			type = "zombie"
		else:
			type = "demon"
			
		var new_enemy = enemy_factory.select_enemy(type)
	
		if player:
			new_enemy.player_target = player
	
		if get_parent():
			var spawn_position = _obtener_posicion()
		
			if spawn_position == null:
				print("No se pudo encontrar una posición válida de spawn")
				return
				
			get_parent().add_child.call_deferred(new_enemy)
			
			new_enemy.global_position = spawn_position
			
			GameData.current_enemies += 1
			
	
	if path:
		if  goeling == null:
			return
			
		var new_enemy = goeling.instantiate()
		var path_follow = PathFollow3D.new()
		path_follow.add_child(new_enemy)
		path.add_child(path_follow)
		
		new_enemy.global_position = _obtener_posicion()
		

func _obtener_posicion():
	# Calculamos un desplazamiento aleatorio en función de un radio aleatorio, modificable por nosotros.
	var offset_x = randf_range(-spawn_radius, spawn_radius)
	var offset_z = randf_range(-spawn_radius, spawn_radius)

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
	
#func enemigo_por_rondas() -> String:
	#var prob_zombie= max(100 - (numero_ronda*^10),0) 
	#var prob_demon= clamp(ronda_actual * 8,0,80)
	
	#var total = prob_zombie + proba_demon
	#var porcentaje = randf_range(0,total)
	#if porcentaje < prob_zombie:
		#return  "zombie"
	#else:
		#return "demon"

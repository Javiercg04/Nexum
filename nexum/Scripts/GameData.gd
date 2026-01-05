extends Node

#Cosas para las rondas
#signal siguiente_ronda(ronda_actual: int)
#var numero_rondas: int = 0

#Control de enemigos contando todos los spawners
var enemigos_vivos_totales: int = 0
#var enemigos_por_ronda: int = 0
var MAX_ENEMIES_PANTALLA: int = 50

var weapon_stats = {
	"pistola": {
		"damage": 10,
		"fire_rate": 0.5,
		"spread": 0.0,
		"shot_count": 1,
		"automatic": false,
		"damage_dropoff": false,
		"max_range": 10
		
	},
	"subfusil": {
		"damage": 5,
		"fire_rate": 0.1,
		"spread": 0.0,
		"shot_count": 1,
		"automatic": true,
		"damage_dropoff": false,
		"max_range": 10
	},
	"escopeta": {
		"damage": 20, 
		"fire_rate": 1.0,
		"spread": 2.0,
		"shot_count": 5,
		"automatic": false,
		"damage_dropoff": true,
		"max_range": 10
	},
	"fusil": {
		"damage": 17, 
		"fire_rate": 0.3,
		"spread": 0.01,
		"shot_count": 1,
		"automatic": true,
		"damage_dropoff": true,
		"max_range": 50.0
	}
}

var rarity_multipliers = {
	"comun": 1.0,      
	"rara": 1.5,       
	"epica": 2.0,      
	"legendaria": 3.0  
}

func get_weapon_config(weapon_type: String, rarity: String) -> Dictionary:
	var base = weapon_stats[weapon_type].duplicate()
	var mult = rarity_multipliers[rarity]
	
	# Aplicamos la magia de la rareza
	base["damage"] = int(base["damage"] * mult)
	
	return base

#func _cambiar_ronda():
	#numero_rondas += 1
	#enemigos_por_ronda = numero_rondas*5
	#cambio_ronda.emit(numero_rondas)
	#emit_signal("cambio_ronda",numero_rondas)

#Hay que esperar para iniciar la primera ronda después eso ya no valdrá de 0
#Se añade posteriormente al script.
func _solicitar_spawn() -> bool:
	if enemigos_vivos_totales < MAX_ENEMIES_PANTALLA:
		enemigos_vivos_totales += 1
		return true
	else:
		return false

func _enemigo_eliminado():
	enemigos_vivos_totales -= 1
	#if enemigos_por_spawnear and enemigos_vivos_totales <= 0:
		#await.get_tree().create_timer(3.0).timeout
		#_cambiar_ronda()

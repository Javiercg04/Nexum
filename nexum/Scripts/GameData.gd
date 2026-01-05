extends Node

#Cosas para las rondas
#signal siguiente_ronda(ronda_actual: int)
#var numero_rondas: int = 0

#Control de enemigos contando todos los spawners
var current_enemies: int = 0
#var enemigos_por_ronda: int = 0
const MAX_ENEMIES: int = 50

var weapon_stats = {
	"pistola": {
		"damage": 10,
		"fire_rate": 0.5,
		"spread": 0.0,
		"shot_count": 1,
		"automatic": false,
		"damage_dropoff": false,
		"max_range": 10,
		"model": "res://Weapons/blaster-a.fbx",
		"bullet": "res://Weapons/Bullets/bullet_pistol.tscn"
		
	},
	"subfusil": {
		"damage": 5,
		"fire_rate": 0.1,
		"spread": 0.0,
		"shot_count": 1,
		"automatic": true,
		"damage_dropoff": false,
		"max_range": 10,
		"model": "res://Weapons/blaster-d.fbx",
		"bullet": "res://Weapons/Bullets/bullet_SMG.tscn"
	},
	"escopeta": {
		"damage": 20, 
		"fire_rate": 1.0,
		"spread": 2.0,
		"shot_count": 5,
		"automatic": false,
		"damage_dropoff": true,
		"max_range": 10,
		"model":  "res://Weapons/blaster-l.fbx",
		"bullet": "res://Weapons/Bullets/bullet_shotgun.tscn"
	},
	"fusil": {
		"damage": 17, 
		"fire_rate": 0.3,
		"spread": 0.01,
		"shot_count": 1,
		"automatic": true,
		"damage_dropoff": true,
		"max_range": 50.0,
		"model": "res://Weapons/blaster-f.fbx",
		"bullet": "res://Weapons/Bullets/bullet_rifle.tscn"
	}
}

## Multiplicadores de daño en función de la rareza del arma
var rarity_multipliers = {
	"common": 1.0,      
	"rare": 1.5,       
	"epic": 2.0,      
	"legendary": 3.0  
}

## Funcion para obtener las stats de un arma y rareza concretas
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
	if current_enemies < MAX_ENEMIES:
		current_enemies += 1
		return true
	else:
		return false

func _enemigo_eliminado():
	current_enemies -= 1
	#if enemigos_por_spawnear and enemigos_vivos_totales <= 0:
		#await.get_tree().create_timer(3.0).timeout
		#_cambiar_ronda()
	
	
# ------------------------ SISTEMA DE PUNTUACION -------------------------------------
## Puntuación global de la partida
var score: int = 0
## Ronda actual del juego
var current_round: int = 1

## Puntuación de los distintos enemigos a 2/1/2026
var enemy_scores = {
	"zombie": 10,
	"Demon": 20,
	"Goleling": 500
}

signal score_updated(score)

## Manda una señal a la UI con la puntuación actualizada
func add_kill_score(enemy_type: String):
	# 1. Obtenemos puntos base
	var base_points = enemy_scores.get(enemy_type, 10)
	
	# 2. Calculamos el Multiplicador de Ronda
	var round_multiplier = 1.0 + (current_round * 0.1)
	
	# 3. Calculamos total
	var final_points = int(base_points * round_multiplier)
	
	# 4. Sumamos y avisamos
	score += final_points
	emit_signal("score_updated", score)
	
	print("Muerte: ", enemy_type, " | Puntos: ", final_points, " | Total: ", score)

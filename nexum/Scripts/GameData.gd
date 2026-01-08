extends Node

var current_enemies: int = 0
var current_round: int = 1
const MAX_ENEMIES: int = 50


var weapon_stats = {
	"pistol": load("res://Resources/Weapons/pistol.tres"),
	"SMG": load("res://Resources/Weapons/SMG.tres"),
	"shotgun": load("res://Resources/Weapons/shotgun.tres"),
	"rifle": load("res://Resources/Weapons/rifle.tres"),
}

var rarity_multipliers = {
	"common": 1.0,      
	"rare": 1.5,       
	"epic": 2.0,      
	"legendary": 3.0  
}

var round_data = {
	3: preload("res://Resources/Rounds/round1-3.tres"),
	6: preload("res://Resources/Rounds/round4-6.tres"),
	9: preload("res://Resources/Rounds/round7-9.tres")
}

func reset():
	current_round = 1
	current_enemies = 0
	
func next_round():
	current_round += 1
	current_enemies = 0

func get_current_round_data() -> RoundData:
	for r in round_data.keys():
		if current_round <= r:
			return round_data[r]
	return null

func get_current_loot_table() -> LootTable:
	return get_current_round_data().loot_table

func get_current_budget():
	var current_round_data = get_current_round_data()
	return current_round_data.base_budget + current_round_data.round_budget * (current_round - current_round_data.first_round)

func get_weapon_config(weapon_type: String, rarity: String) -> WeaponData:
	var base = weapon_stats[weapon_type].duplicate()
	var mult = rarity_multipliers[rarity]
	
	base.damage = int(base.damage * mult)
	base.rarity = rarity
	
	return base

func can_spawn(local_enemies: int) -> bool:
	return local_enemies < get_current_round_data().max_simultaneous_enemies and current_enemies < MAX_ENEMIES
		
func _enemigo_eliminado():
	current_enemies -= 1
		
		
func get_current_loot_weights() -> Dictionary:
	## Rondas 1-3: Casi todo común, imposible legendario
	#if current_round <= 3:
		#return {"common": 80, "rare": 20, "epic": 0, "legendary": 0}
	#
	## Rondas 4-9: Empieza a salir lo bueno
	#elif current_round <= 9:
		#return {"common": 50, "rare": 35, "epic": 14, "legendary": 1}
	#
	## Rondas 10+: ¡Fiesta de loot!
	#else:
		#return {"common": 20, "rare": 30, "epic": 40, "legendary": 10}
	return get_current_round_data().rarities_weights
	
func get_current_possible_weapons() -> Array:
	return get_current_round_data().weapon_unlocks
	
	

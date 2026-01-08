extends Resource
class_name RoundData

@export var first_round: int = 1
@export var last_round: int = 3

@export_category("Enemies")
@export var spawn_table: EnemySpawnTable
@export var base_budget: int = 100
@export var round_budget: int = 20
@export var max_simultaneous_enemies: int = 5
@export var spawn_delay: float = 2.0

@export_category("Weapons")
@export var weapon_unlocks: Array[String] = []
@export var rarities_weights: Dictionary[String,int] = {
	"common": 0,
	"rare": 0,
	"epic": 0,
	"legendary": 0
}

@export_category("LootTables")
@export var loot_table: LootTable

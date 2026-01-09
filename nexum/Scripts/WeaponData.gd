# WeaponData.gd
extends Resource
class_name WeaponData

@export_group("Visuals")
@export var weapon_type: String 
@export var model: PackedScene
@export var bullet_scene: PackedScene
@export var rarity: String

@export_group("Core Stats")
@export var damage: int = 10
@export var fire_rate: float = 0.5
@export var max_range: float = 10.0

@export_group("Behavior")
@export var spread: float = 0.0
@export var shot_count: int = 1
@export var automatic: bool = false
@export var damage_dropoff: bool = false

extends Resource
class_name EnemyData

@export var enemy_name: String
@export var scene: PackedScene
@export var spawn_cost: int = 10
@export var speed: float = 5
@export var strength: float = 10
@export var health: float = 50
@export var points: int = 10
@export_enum("ground","path") var type: String

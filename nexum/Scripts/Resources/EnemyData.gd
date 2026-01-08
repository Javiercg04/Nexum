extends Resource
class_name EnemyData

@export var enemy_name: String
@export var scene: PackedScene
@export var speed: float = 5
@export var points: int = 10
@export_enum("ground","path") var type: String

extends CharacterBody3D
class_name Enemy

signal died

@onready var navigation = get_node_or_null("NavigationAgent3D")

@onready var anim_player = $AnimationPlayer
@onready var anim_tree = $AnimationTree
@onready var state_machine = anim_tree.get("parameters/playback")

@export var player_target : Player = null

@export var attack_cooldown: float = 1
var onCooldowm: bool = false
var dying: bool = false

@export var health: Health

@export var speed = 4.0
@export var strength: float = 50.0
@export var enemy_points: int = 0

func setup_enemy(data: EnemySpawnEntry):
	health.setup(data.health)
	speed = data.enemy.speed
	strength = data.strength
	enemy_points = data.enemy.points

func set_movement_target_position(target: Vector3):
	navigation.set_target_position(target)

func die() -> void:
	if dying:
		return
		
	dying = true
	Achievements.on_enemy_died(self)
	died.emit(enemy_points)
	
	
	var manager = get_tree().get_first_node_in_group("Tutorial")
	if manager:
		manager.complete_step(manager.Steps.ENEMIES)
	
	set_physics_process(false)
	velocity = Vector3.ZERO

	$CollisionShape3D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape3D.set_deferred("disabled", true)

	var parent = get_parent()
	
	if parent is EnemyPathFollow:
		parent.queue_free()
	
	var map = get_tree().current_scene
	call_deferred("reparent",map,true)
	
	state_machine.travel("die")
	
	await get_tree().create_timer(2.0).timeout
	drop_loot()
	queue_free()

func take_damage(damage: float):
	if dying:
		return
	health.take_damage(damage)
		
func drop_loot():
	var loot = GameData.get_current_loot_table().get_scene()
	
	if loot == null:
		return
	
	var instance = loot.instantiate()
	get_tree().root.add_child(instance)
	instance.global_position = global_position
	return
	

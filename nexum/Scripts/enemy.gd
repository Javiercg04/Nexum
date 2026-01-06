extends CharacterBody3D
class_name Enemy

#@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var navigation = get_node_or_null("NavigationAgent3D")
@onready var anim_player = $AnimationPlayer
@onready var anim_tree = $AnimationTree
@onready var state_machine = anim_tree.get("parameters/playback")

@export var speed = 4.0
## Tipos de enemigos aceptados a 1/1/2026
@export_enum("zombie", "Demon", "Goleling") var enemy_type: String = "zombie"
@export var strength: float = 50.0
@export var max_health: float = 100.0
var health: float = 100.0
@export var attack_cooldown: float = 1
var onCooldowm: bool = false
var dying: bool = false

var player_target : Player = null


@export var drop_items := {
	"nothing": { "scene": null, "chance": 10 },
	"glass": {
		"scene": preload("res://Shield/Scenes/glass.tscn"),
		"chance": 20
	},
	"bottle": {
		"scene": preload("res://Shield/Scenes/bottle.tscn"),
		"chance": 15
	},
	"barrel": {
		"scene": preload("res://Shield/Scenes/barrel.tscn"),
		"chance": 10
	},
	"apple": {
		"scene": preload("res://Healing/Scenes/apple.tscn"),
		"chance": 20
	},
	"burger": {
		"scene": preload("res://Healing/Scenes/burger.tscn"),
		"chance": 15
	},
	"cake": {
		"scene": preload("res://Healing/Scenes/cake.tscn"),
		"chance": 10
	}
}

#Weapons:
var weapon: Node3D = null


func set_movement_target_position(target: Vector3):
	navigation.set_target_position(target)
	pass


func die() -> void:
	if dying:
		return
		
	dying = true

	var map = get_tree().current_scene
	reparent(map,true)
	var parent = get_parent()
	
	if parent is PathFollow3D:
		parent.queue_free()
	
	set_physics_process(false)
	velocity = Vector3.ZERO

	$CollisionShape3D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape3D.set_deferred("disabled",true)
	
	state_machine.travel("die")
	GameData.add_kill_score(enemy_type)
	
	await get_tree().create_timer(2.0).timeout
	drop_loot()
	GameData._enemigo_eliminado()
	queue_free()

func take_damage(damage: float):
	
	var health_bar := $Health/Sprite3D
	
	if health_bar:
		health_bar.take_damage(damage)
	health -= damage
	
	if health <= 0:
		die()
		return
		
		
func drop_loot():
	var random = randi() % 100
	
	var accumulated := 0
	for item in drop_items.values():
		accumulated += item["chance"]
		if random < accumulated:
			if item["scene"] == null:
				return
			var instance = item["scene"].instantiate()
			get_tree().root.add_child(instance)
			instance.global_position = global_position
			return
	

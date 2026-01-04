extends RigidBody3D

@export var pickup_scene: PackedScene
@export var base_points_required: int = 5
@export var points_increment: int = 5
@export var auto_close_time: float = 1.5

@export var possible_weapons := {
	"pistola": preload("res://Weapons/PickUpScenes/PickupPistol.tscn"),
	"subfusil": preload("res://Weapons/PickUpScenes/PickupSMG.tscn"),
	"escopeta": preload("res://Weapons/PickUpScenes/PickupShotgun.tscn"),
	"fusil": preload("res://Weapons/PickUpScenes/PickupRifle.tscn")
}

@export var rarity_weights := {
	"comun": 60,
	"rara": 25,
	"epica": 10,
	"legendaria": 5
}

@onready var anim_player: AnimationPlayer = $chest/AnimationPlayer
@onready var spawn_point: Marker3D = $WeaponSpawn
@onready var label_prompt: Label3D = $Label3D
@onready var area: Area3D = $Area3D

var player_in_range: Node = null
var is_open := false
var points_required: int

func _ready():
	points_required = base_points_required
	label_prompt.visible = false

	freeze = true

	area.body_entered.connect(_on_area_entered)
	area.body_exited.connect(_on_area_exited)


func _process(_delta):
	if player_in_range == null:
		return

	if Input.is_action_just_pressed("interact") and not is_open:
		try_open_chest()


func try_open_chest():
	open_chest()


func open_chest():
	
	#if (player.get_points() >= points_required):
		is_open = true
		points_required += points_increment

		label_prompt.visible = false
		anim_player.play("open")

		await anim_player.animation_finished
		spawn_pickup()

		await get_tree().create_timer(auto_close_time).timeout
		close_chest_auto()


func close_chest_auto():
	anim_player.play_backwards("open")
	await anim_player.animation_finished
	is_open = false


func spawn_pickup():
	var rarity = roll_rarity()
	var weapon_data = roll_weapon() 

	var pickup = weapon_data.scene.instantiate()
	pickup.global_transform = spawn_point.global_transform

	if "weapon_id" in pickup:
		pickup.weapon_id = weapon_data.type 
	elif "weapon_type" in pickup:
		pickup.weapon_type = weapon_data.type
	
	pickup.rarity = rarity
	
	if pickup.has_method("configurar_pickup"): # Si usas la versión antigua
		pickup.configurar_pickup(weapon_data.type, rarity)
	elif pickup.has_method("update_visuals"):
		pickup.update_visuals()
	# ------------------

	get_tree().current_scene.add_child(pickup)

func roll_weapon() -> Dictionary:
	var keys = possible_weapons.keys()
	var type = keys.pick_random()

	return {
		"type": type,
		"scene": possible_weapons[type]
	}


func roll_rarity() -> String:
	var total := 0
	for v in rarity_weights.values():
		total += v

	var roll := randi() % total
	var acc := 0

	for rarity in rarity_weights.keys():
		acc += rarity_weights[rarity]
		if roll < acc:
			return rarity

	return "comun"


func _on_area_entered(body):
	if body.is_in_group("player"):
		player_in_range = body
		update_label()

func _on_area_exited(body):
	if body == player_in_range:
		player_in_range = null
		label_prompt.visible = false


func update_label():
	label_prompt.visible = true
	label_prompt.text = "Pulsa E para abrir (%d pts necesarios)" % points_required

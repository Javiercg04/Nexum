extends RigidBody3D

@export var pickup_scene: PackedScene
@export var base_points_required: int = 0
@export var points_increment: int = 200
@export var auto_close_time: float = 1.5

@export var hud: HUD

@export var weapon_scene: PackedScene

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
	
	if (hud.score >= points_required):
		is_open = true
		points_required += points_increment
		update_label()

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
	var weapon_type = roll_weapon()

	var pickup = weapon_scene.instantiate()
	pickup.global_transform = spawn_point.global_transform
	
	
	pickup.rarity = rarity
	pickup.weapon_type = weapon_type
	
	if pickup.has_method("update_visuals"):
		pickup.update_visuals()

	get_tree().current_scene.add_child(pickup)


func roll_weapon() -> String:
	var keys = GameData.get_current_possible_weapons()
	return keys.pick_random() if not keys.is_empty() else "pistol"


func roll_rarity() -> String:
	var rarities = GameData.get_current_loot_weights()
	
	var total := 0
	for v in rarities.values():
		total += v

	var roll := randi() % total
	var acc := 0

	for rarity in rarities.keys():
		acc += rarities[rarity]
		if roll < acc:
			return rarity

	return "common"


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

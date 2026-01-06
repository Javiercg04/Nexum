extends Area3D
class_name PickupWeapon

var weapon_scene_to_give: PackedScene = load("res://Weapons/Guns/weapon.tscn")
@export_enum("pistola", "subfusil", "escopeta", "fusil") var weapon_type: String = "pistola"
@export_enum("common", "rare", "epic", "legendary") var rarity: String = "epic"
@onready var label_prompt: Label3D = $Label3D
@onready var particles = $Particles
@onready var mesh = $MeshInstance3D

var type_model = {
	"pistol": "res://Weapons/blaster-a.fbx",
	"SMG": "res://Weapons/blaster-d.fbx",
	"shotgun": "res://Weapons/blaster-l.fbx",
	"rifle": "res://Weapons/blaster-f.fbx"
}

var rarity_materials = {
	"common": "res://Weapons/RarityMaterials/common.tres",
	"rare": "res://Weapons/RarityMaterials/rare.tres",
	"epic": "res://Weapons/RarityMaterials/epic.tres",
	"legendary": "res://Weapons/RarityMaterials/lengendary.tres"
}

# --- Variables Visuales  ---
@export var rotation_speed: float = 1.5
@export var float_amplitude: float = 0.05
@export var float_speed: float = 2.0
var base_height: float = 0.0
var time: float = 0.0
@export var lifetime: float = 10.0

var player_in_range = null 

func _ready() -> void:
	base_height = position.y
	init_destroy()
	if label_prompt: label_prompt.visible = false
	update_visuals()

func _process(delta: float) -> void:
	# Visuales
	rotation.y += rotation_speed * delta
	time += delta
	position.y = base_height + sin(time * float_speed) * float_amplitude

	if player_in_range != null and Input.is_action_just_pressed("interact"):
		pick_up_weapon()

func _on_body_entered(body):
	
	if body.has_method("add_weapon"):
		player_in_range = body  
		if label_prompt:
			_update_prompt_text()
			label_prompt.visible = true 
		

func _on_body_exited(body: Node3D) -> void:
	if body == player_in_range:
		player_in_range = null
		if label_prompt: label_prompt.visible = false

func pick_up_weapon():
	if weapon_scene_to_give == null:
		return
		
	if player_in_range != null:
		# 1. Buscamos los stats en el diccionario global
		var stats = GameData.get_weapon_config(weapon_type, rarity)
		
		var weapon: Weapon = weapon_scene_to_give.instantiate()
		weapon.configure(stats, weapon_type, rarity)
		
		# 2. Se lo damos al jugador
		player_in_range.add_weapon(weapon)
		
		# 3. Borramos el objeto del suelo
		queue_free()
		
func update_visuals():
	if particles:
		var base_mesh = particles.draw_pass_1
		if base_mesh and base_mesh.material:
			var unique_material = load(rarity_materials.get(rarity, "res://Weapons/RarityMaterials/common.tres"))
			particles.material_override = unique_material
	if mesh:
		mesh.add_child(load(type_model.get(weapon_type)).instantiate())
			
func init_destroy():
	# 1. Esperamos los 10 segundos
	await get_tree().create_timer(lifetime).timeout
	
	if not is_instance_valid(self) or not is_inside_tree():
		return

	var tween = create_tween()
	tween.tween_property(self, "scale", Vector3.ZERO, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	await tween.finished
	queue_free()

func _update_prompt_text() -> void:
	if not label_prompt:
		return
	var key_text := Keybinds.get_key_text("interact")
	label_prompt.text = "[%s] Recoger %s" % [key_text, weapon_type]

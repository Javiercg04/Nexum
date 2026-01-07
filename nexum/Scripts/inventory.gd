extends Node
class_name Inventory

signal inventory_changed

var inventory: Array[Weapon] = [null,null,null]
var current_slot: int = 0
@export var max_items = 3

@export var pickup_weapon: PackedScene

@export var UISlots: HBoxContainer

var weapon_sprites = {
	"pistol": preload("res://Components/Inventory/pistol.png"),
	"rifle": preload("res://Components/Inventory/rifle.png"),
	"shotgun": preload("res://Components/Inventory/shotgun.png"),
	"SMG": preload("res://Components/Inventory/SMG.png")
}

var rarity_colors = {
	"common": Color(0.2, 1.0, 0.2, 0.5),
	"rare": Color(0.2, 0.6, 1.0, 0.5),
	"epic": Color(0.6, 0.2, 1.0, 0.5),
	"legendary": Color(1.0, 0.6, 0.2, 0.5)
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _process(_delta):
	if Input.is_action_just_pressed("scroll_down"):
		current_slot = posmod(current_slot + 1, max_items)
		inventory_changed.emit()
		_ui_update()
		
	if Input.is_action_just_pressed("scroll_up"):
		current_slot = posmod(current_slot - 1, max_items)
		inventory_changed.emit()
		_ui_update()
		
	if Input.is_action_just_pressed("slot1"):
		current_slot = 0
		inventory_changed.emit()
		_ui_update()
	if Input.is_action_just_pressed("slot2"):
		current_slot = 1
		inventory_changed.emit()
		_ui_update()
	if Input.is_action_just_pressed("slot3"):
		current_slot = 2
		inventory_changed.emit()
		_ui_update()
	
	if Input.is_action_just_pressed("drop"):
		if inventory[current_slot]:
			drop_item()
			inventory_changed.emit()
			_ui_update()
		

func get_weapon(index: int) -> Weapon:
	return inventory[index]

func get_current_weapon() -> Weapon:
	return inventory[current_slot]
	
func add_weapon(weapon: Weapon):
	if inventory[current_slot] == null:
		inventory[current_slot] = weapon
		inventory_changed.emit()
		_ui_update()
		return
	
	elif free_slots() > 0:
		var empty_slot = 0
		while inventory[empty_slot] != null:
			empty_slot += 1
		inventory[empty_slot] = weapon
		inventory_changed.emit()
		_ui_update()
		return
	
	else:
		drop_item()
		
		inventory[current_slot] = weapon
		inventory_changed.emit()
		_ui_update()

func free_slots():
	var free = 0
	for w in inventory:
		if w == null:
			free += 1
	return free

func _ui_update():
	var children = UISlots.get_children()
	
	for i in range(max_items):
		if i >= children.size():
			break
			
		var panel = children[i]
		var icon: TextureRect = panel.get_node("Sprite")
		var background: ColorRect = panel.get_node("Background")
		
		var weapon = inventory[i] 
		if weapon != null:
			var sprite = weapon_sprites.get(weapon.stats.weapon_type)
			icon.texture = sprite
			var rarity_color = rarity_colors.get(weapon.stats.rarity)
			print(rarity_color)
			background.color = rarity_color
		else:
			icon.texture = null
			background.color = Color(0,0,0,0)
		
		if i == current_slot:
			panel.self_modulate = Color(0.257, 1.5, 1.5, 1.0) # Brilla
		else:
			panel.self_modulate = Color(1, 1, 1) # Normal

func drop_item():
	var pickup = pickup_weapon.instantiate()
	pickup.global_transform = get_parent().global_transform
	pickup.position.y = 1.5
	
	pickup.rarity = inventory[current_slot].stats.rarity
	pickup.weapon_type = inventory[current_slot].stats.weapon_type
	
	if pickup.has_method("update_visuals"):
		pickup.update_visuals()

	get_tree().current_scene.add_child(pickup)
	
	inventory[current_slot] = null

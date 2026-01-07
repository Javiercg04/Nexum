extends CharacterBody3D
class_name Player

@onready var weapon_hitbox = $"character-d/root/torso/arm-left/Area3D"

@onready var anim_player = $AnimationPlayer
@onready var anim_tree = $AnimationTree
@onready var state_machine = anim_tree.get("parameters/playback")
@onready var camera = $SpringArm3D/Camera3D
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var view_camera: Camera3D = get_viewport().get_camera_3d()
@export var weapon_holder: Node3D

@export var SPEED = 10.0
@export var JUMP_VELOCITY = 5.5
@export var strength = 10


#Variables de vida:
@export var health: Health
@export var shield: Shield
@export var inventory: Inventory

var can_take_damage = true
var damage_timeout = 1.0

const BLEND_SPEED = 10.0

func _ready():
	inventory.inventory_changed.connect(_on_inventory_changed)

func get_mouse_position_3d() -> Vector3:
	var mouse_pos = get_viewport().get_mouse_position()
	var drop_plane = Plane(Vector3.UP, global_position.y)
	var ray_origin = view_camera.project_ray_origin(mouse_pos)
	var ray_normal = view_camera.project_ray_normal(mouse_pos)
	return drop_plane.intersects_ray(ray_origin, ray_normal)

func rotate_to_mouse(delta: float):
	var intersection_point = get_mouse_position_3d()
	
	if intersection_point:
		var look_direction = intersection_point - global_position
		var target_angle = atan2(look_direction.x, look_direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, delta * 10.0)

func _physics_process(delta: float) -> void:
	# 1. Gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# 2. Salto
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	# 3. Movimiento
	var input_dir = Input.get_vector("left", "right", "forward", "backward")
	var direction = Vector3(input_dir.x, 0, input_dir.y).normalized()
	
	if direction != Vector3.ZERO:
		anim_tree.set("parameters/BlendTree/Movement/blend_position", Vector2(0, 1))
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		anim_tree.set("parameters/BlendTree/Movement/blend_position", Vector2(0, 0))
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	# 4. Rotación
	if !anim_tree.get("parameters/BlendTree/AttackType/active"):
		if direction != Vector3.ZERO:
			var target_rotation = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, 0.15)
	else:
		rotate_to_mouse(delta)

	if inventory.get_current_weapon() != null:
		var attacking = false
		
		# Lógica Híbrida:
		# 1. ¿Acabas de pulsar? (Prioridad al clic inicial para disparar SIEMPRE la primera bala)
		if Input.is_action_just_pressed("attack"):
			attacking = true
			
		# 2. ¿Mantienes pulsado Y el arma es automática? (Para la ráfaga continua)
		elif Input.is_action_pressed("attack") and inventory.get_current_weapon().stats.automatic == true:
			attacking = true
			
		
		if attacking:
			rotate_to_mouse(delta) 
			shoot()

	var move_speed = Vector2(velocity.x,velocity.z).length()
	
	if inventory.get_current_weapon():
		var target_hold = 0.0 if move_speed > 0 else 1.0
		var current_hold = anim_tree.get("parameters/BlendTree/Blend2/blend_amount")
		var new_hold = lerp(float(current_hold), target_hold, delta * BLEND_SPEED)
		anim_tree.set("parameters/BlendTree/Blend2/blend_amount", new_hold)
	
	move_and_slide()
	
func add_weapon(weapon: Weapon):
	inventory.add_weapon(weapon)
	
func _on_inventory_changed():
	for child in weapon_holder.get_children():
		weapon_holder.remove_child(child)
	if inventory.get_current_weapon():
		weapon_holder.add_child(inventory.get_current_weapon())

func take_damage(damage: float):
	
	if shield.current_shield >= damage:
		shield.take_damage(damage)
		return
	else:
		var shield_damage = shield.current_shield
		var leftover = damage - shield_damage
		
		shield.take_damage(shield_damage)
		health.take_damage(leftover)
	
	can_take_damage = false
	await get_tree().create_timer(damage_timeout).timeout
	can_take_damage = true
	
func die():
	if not is_physics_processing():
		return
		
	set_physics_process(false)
	velocity = Vector3.ZERO

	$CollisionShape3D.set_deferred("disabled", true)
	
	state_machine.travel("die") 
	
	await get_tree().create_timer(2.0).timeout
	queue_free()
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		if !anim_tree.get("parameters/BlendTree/AttackType/active"):
			if not inventory.get_current_weapon():
				# 1. Le decimos al AnimationTree que cambie a la rama de "attack"
				anim_tree.set("parameters/BlendTree/Transition/transition_request", "attack")
				
				# 2. Disparamos la animación (OneShot)
				anim_tree.set("parameters/BlendTree/AttackType/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
			
				# 3. Lógica de la Hitbox (Sincronización del daño con el movimiento del brazo)
				await get_tree().create_timer(0.2).timeout
				
				# Activamos la detección de colisiones del arma/puño
				if weapon_hitbox: 
					weapon_hitbox.monitoring = true
				
				await get_tree().create_timer(0.2).timeout
				
				if weapon_hitbox:
					weapon_hitbox.monitoring = false
				
		
func heal(amount: float) -> void:
	health.heal(amount)
	
func get_shield(amount: float) -> void:
	print(amount)
	shield.grant_shield(amount)


func _on_area_3d_area_entered(area: Area3D) -> void:
	var target = area.get_parent()
	print("attacked")
	if target.has_method("take_damage"):
		target.take_damage(strength)
		set_deferred("monitoring", false)
		
		
func shoot():
	
	var weapon = inventory.get_current_weapon()
	
	if not weapon.can_shoot:
		return 
	
	anim_tree.set("parameters/BlendTree/Transition/transition_request", "shoot")
	anim_tree.set("parameters/BlendTree/AttackType/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	anim_tree.set("parameters/BlendTree/AttackType/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	
	if weapon.has_method("shoot"):
		var target = get_mouse_position_3d()
		if target:
			inventory.get_current_weapon().shoot(target)
		else:
			inventory.get_current_weapon().shoot()

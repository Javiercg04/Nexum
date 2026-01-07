extends Enemy

@onready var weapon_hitbox = $"character-l/root/torso/arm-right/Area3D"
@onready var sound = $Zombie
@export var weapon_holder: Node3D
var current_weapon: Weapon = null
const ATTACK_RANGE = 10.0

func _ready() -> void:
	navigation.target_desired_distance = 1.5 if not current_weapon else 6
	navigation.path_desired_distance = 0.5
	strength = 3
	
	sound.bus = "Sounds"
	sound.stream.loop = true
	sound.play()

	set_movement_target_position(Vector3(0,0,0))
	
	if weapon_holder.get_child_count() > 0:
		current_weapon = weapon_holder.get_child(0)

func _physics_process(delta: float) -> void:
	
	if player_target == null:
		return

	var current_node = state_machine.get_current_node()
	
	if current_node == "attack":
		velocity.x = move_toward(velocity.x,0,speed)
		velocity.z = move_toward(velocity.z,0,speed)
		move_and_slide()
		return
		
	var distance_to_player = global_position.distance_to(player_target.global_position)
	print(distance_to_player)
	if distance_to_player <= ATTACK_RANGE and current_weapon != null:
		shoot()
		
	set_movement_target_position(player_target.global_position)
	
	if navigation.is_navigation_finished() && !anim_tree.get("parameters/BlendTree/AttackType/active") && current_weapon == null:
		attack()
	
	var current_position = global_position
	var next_path_position = navigation.get_next_path_position()
	var direction = (next_path_position - current_position).normalized()
	
	
	if direction != Vector3.ZERO:
		if distance_to_player > ATTACK_RANGE:
			var target_rotation = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, 0.2)
		
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		anim_tree.set("parameters/BlendTree/Movement/blend_position", Vector2(1, 0))
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		anim_tree.set("parameters/BlendTree/Movement/blend_position", Vector2(0, 0))

	move_and_slide()
	
func shoot():
	if not current_weapon.can_shoot:
		return 
	
	# Activar animaciones de disparo (usando los mismos parámetros que el Player)
	anim_tree.set("parameters/BlendTree/Transition/transition_request", "shoot")
	anim_tree.set("parameters/BlendTree/AttackType/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	
	# Ejecutar el método shoot del arma pasando la posición del jugador
	if current_weapon.has_method("shoot"):
		current_weapon.shoot(player_target.global_position)
		

func attack():
	anim_tree.set("parameters/BlendTree/Transition/transition_request", "attack")
	anim_tree.set("parameters/BlendTree/AttackType/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
			
	await get_tree().create_timer(0.2).timeout
	
	if weapon_hitbox: 
		weapon_hitbox.monitoring = true
	
	#deal_damage()
	await get_tree().create_timer(attack_cooldown).timeout
	if weapon_hitbox: 
		weapon_hitbox.monitoring = false

func _on_area_3d_area_entered(area: Area3D) -> void:
	var target = area.get_parent()
	if target.has_method("take_damage"):
		target.take_damage(strength)
		set_deferred("monitoring", false)

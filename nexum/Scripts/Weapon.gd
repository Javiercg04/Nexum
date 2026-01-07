extends Node3D
class_name Weapon

@export var stats: WeaponData

# --- REFERENCIAS ---
@onready var muzzle = $Muzzle
@onready var timer = $ShootTimer
@onready var model_container = $Model
@onready var sound = $Shoot

var can_shoot: bool = true

func configure(_stats: WeaponData):
	stats = _stats
	print(stats)

func _ready():
	timer.wait_time = stats.fire_rate
	model_container.add_child(stats.model.instantiate())

func shoot(target_point: Vector3 = Vector3.ZERO):
	if not can_shoot or stats.bullet_scene == null:
		return
	
	# Repetimos el proceso por cada bala que tenga el arma
	for i in range(stats.shot_count):
		var new_bullet = stats.bullet_scene.instantiate()
		
		
		# 1. Posición inicial
		new_bullet.global_position = muzzle.global_position
		
		# 2. Configurar datos de la bala (Daño y Distancia)
		new_bullet.damage = stats.damage
		new_bullet.start_position = muzzle.global_position
		new_bullet.max_range = stats.max_range
		new_bullet.damage_dropoff = stats.damage_dropoff
		get_tree().root.add_child(new_bullet)
		
		# 3. Configuración del Spread
		if target_point != Vector3.ZERO:
			# Calculamos una desviación aleatoria
			var spread_offset = Vector3.ZERO
			if stats.spread > 0:
				spread_offset = Vector3(
					randf_range(-stats.spread, stats.spread), 
					0, 
					randf_range(-stats.spread, stats.spread)
				)
			
			# Sumamos la desviación al objetivo original
			var final_target = target_point + spread_offset
			
			# Mantenemos la altura del muzzle para que no dispare al suelo
			var aim_target = Vector3(final_target.x, muzzle.global_position.y, final_target.z)
			
			new_bullet.look_at(aim_target, Vector3.UP)
		else:
			# Si no hay objetivo, aplicamos rotación del muzzle + rotación aleatoria
			new_bullet.global_rotation = muzzle.global_rotation
			if stats.spread > 0:
				new_bullet.rotate_y(deg_to_rad(randf_range(-stats.spread * 5, stats.spread * 5)))
				
		
		sound.play()

	# 4. Control de cadencia 
	can_shoot = false
	timer.wait_time = stats.fire_rate
	timer.start()

# Cuando el timer termina, podemos disparar de nuevo
func _on_shoot_timer_timeout():
	can_shoot = true

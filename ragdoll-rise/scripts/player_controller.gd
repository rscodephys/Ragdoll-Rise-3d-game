extends RigidBody3D

# --- Configuration ---
@export var move_speed: float = 8.0
@export var attack_range: float = 5.0
@export var attack_cooldown: float = 0.5
@export var projectile_scene: PackedScene

# --- State ---
var is_moving: bool = false
var last_attack_time: float = 0.0
var _input_dir: Vector2 = Vector2.ZERO

# --- References ---
@onready var weapon_mount: Node3D = $WeaponMount

func _ready():
	# Lock rotation so player doesn't tip over
	lock_rotation = true

func _physics_process(delta):
	handle_input()
	handle_movement(delta)
	handle_stutter_step_combat()

func handle_input():
	# Supports both WASD and Virtual Joystick (for Android)
	_input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

func handle_movement(delta):
	if _input_dir.length() > 0.1:
		is_moving = true
		# Apply physics force for movement (ragdoll style)
		var direction = Vector3(_input_dir.x, 0, _input_dir.y).normalized()
		apply_central_force(direction * move_speed * 100.0 * delta)

		# Rotate character to face movement direction
		var target_look = global_position + direction
		look_at(Vector3(target_look.x, global_position.y, target_look.z), Vector3.UP)
	else:
		is_moving = false
		# Dampen velocity quickly when stopping (crisp controls)
		linear_velocity = linear_velocity.lerp(Vector3.ZERO, 10 * delta)

func handle_stutter_step_combat():
	# The Core Mechanic: Only attack when stationary
	if not is_moving:
		var time_now = Time.get_ticks_msec() / 1000.0
		if time_now - last_attack_time > attack_cooldown:
			attack_nearest_enemy()
			last_attack_time = time_now

func attack_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = INF

	for enemy in enemies:
		var dist = global_position.distance_to(enemy.global_position)
		if dist < attack_range and dist < min_dist:
			min_dist = dist
			nearest = enemy

	if nearest:
		weapon_mount.look_at(nearest.global_position, Vector3.UP)
		fire_projectile(nearest)

func fire_projectile(target):
	if projectile_scene == null:
		print("PEW! Attacking: " + target.name + " (no projectile scene set)")
		return

	var proj = projectile_scene.instantiate()
	get_parent().add_child(proj)
	proj.global_position = weapon_mount.global_position

	# Point projectile toward target
	var direction = (target.global_position - weapon_mount.global_position).normalized()
	proj.set_direction(direction)

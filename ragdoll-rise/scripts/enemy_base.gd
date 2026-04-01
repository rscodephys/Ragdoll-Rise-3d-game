extends RigidBody3D

@export var health: float = 100.0
@export var dark_energy_chance: float = 0.2
@export var move_speed: float = 3.0
@export var dark_energy_orb_scene: PackedScene

var player: Node3D = null

func _ready():
	add_to_group("enemies")
	lock_rotation = true
	# Find the player in the scene
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]

func _physics_process(delta):
	if player == null:
		return
	# Basic chasing behavior — swarm towards player
	var direction = (player.global_position - global_position).normalized()
	apply_central_force(direction * move_speed * 100.0 * delta)

func take_damage(amount: float, impact_vector: Vector3):
	health -= amount

	# Active Ragdoll Reaction: Apply impulse on hit
	apply_central_impulse(impact_vector * 5.0)

	if health <= 0:
		die()

func die():
	# 1. Spawn Dark Energy (The Risk/Reward Mechanic)
	if randf() < dark_energy_chance:
		spawn_dark_energy()
	else:
		# Drop a common loot item
		var loot_items = ["helmet_common", "chest_common", "boots_common"]
		GameState.add_loot(loot_items[randi() % loot_items.size()])

	GameState.add_coins(10)
	queue_free()

func spawn_dark_energy():
	if dark_energy_orb_scene == null:
		# Fallback: just add to GameState directly
		GameState.add_dark_energy(1)
		return

	var orb = dark_energy_orb_scene.instantiate()
	orb.global_position = global_position
	get_parent().add_child(orb)

extends RigidBody3D

@export var speed: float = 20.0
@export var damage: float = 25.0
@export var lifetime: float = 3.0

var _direction: Vector3 = Vector3.FORWARD

func _ready():
	# Auto-destroy after lifetime
	var timer = get_tree().create_timer(lifetime)
	timer.timeout.connect(queue_free)

func set_direction(dir: Vector3):
	_direction = dir.normalized()

func _physics_process(delta):
	# Move forward using physics
	linear_velocity = _direction * speed

func _on_body_entered(body: Node):
	if body.is_in_group("enemies"):
		body.take_damage(damage, _direction * speed * 0.1)
		queue_free()

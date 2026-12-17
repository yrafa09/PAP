extends RigidBody2D

signal broken(at: Vector2)

@export var size: = Vector2(26, 22)
@export var durability: = 35.0
@export var tint: = Color("#856143")
@export_range(0.0, 1.0) var friction: = 0.75

func _ready() -> void :
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	gravity_scale = 0.0
	linear_damp = 6.0
	angular_damp = 7.0
	continuous_cd = CCD_MODE_CAST_SHAPE
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = friction
	var collider: = CollisionShape2D.new()
	var rectangle: = RectangleShape2D.new()
	rectangle.size = size
	collider.shape = rectangle
	add_child(collider)

func strike(heading: Vector2, strength: float, contact: Vector2) -> void :
	if is_queued_for_deletion():
		return
	apply_impulse(heading * strength, (contact - global_position).limit_length(size.x * 0.45))
	durability -= strength * 0.16
	if durability <= 0.0:
		broken.emit(position)
		queue_free()

func _draw() -> void :
	var box: = Rect2( - size * 0.5, size)
	draw_rect(Rect2(box.position + Vector2(1, 3), box.size).grow(2), Color(0.05, 0.06, 0.06, 0.4))
	draw_rect(box, tint)
	draw_rect(box.grow(-3), tint.darkened(0.22))
	draw_line(box.position + Vector2(3, 3), box.end - Vector2(3, 3), tint.lightened(0.18), 4.0)

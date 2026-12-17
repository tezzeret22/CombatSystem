extends Area2D

@export var circle_color: Color = Color.WHITE
@export var arc_color: Color = Color.WHITE
@export var line_width: float = 1
@export var move_speed: int = 150

var radius: int = 50
var leash_length: int = 50
var center: Vector2 = Vector2.ZERO
var valid_targets: Array[Combatant] = []

func move(direction: Vector2, delta: float):
	global_position += (direction * move_speed) * delta
	var vector_from_center: Vector2 = global_position - center
	global_position = center + (vector_from_center).limit_length(leash_length)
	
func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, circle_color)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, arc_color, line_width)
	
func setup(new_radius: int, new_leash: int, new_center: Vector2, new_valid_targets: Array):
	$CollisionShape2D.shape.radius = new_radius
	radius = new_radius
	leash_length = new_leash
	center = new_center
	global_position = center
	valid_targets = new_valid_targets
	queue_redraw()

func get_targets() -> Array:
	var overlapping_bodies: Array = get_overlapping_bodies()
	var current_targets: Array[Combatant] = []
	
	for body in overlapping_bodies:
		if valid_targets.has(body):
			current_targets.append(body)

	return current_targets
	

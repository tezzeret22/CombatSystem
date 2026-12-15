extends Area2D

@export var circle_color: Color = Color.WHITE
@export var arc_color: Color = Color.WHITE
@export var line_width: float = 1
@export var move_speed: int = 150

var radius: int = 50
var leash_length: int = 50
var center: Vector2 = Vector2.ZERO

signal area_placed(bodies)

func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("action"):
		area_placed.emit(get_targets())
		return
	
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	global_position += (direction * move_speed) * delta
	var vector_from_center: Vector2 = global_position - center
	global_position = center + (vector_from_center).limit_length(leash_length)
	
func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, circle_color)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, arc_color, line_width)
	
func setup(new_radius: int, new_leash: int, new_center: Vector2):
	$CollisionShape2D.shape.radius = new_radius
	radius = new_radius
	leash_length = new_leash
	center = new_center
	global_position = center
	queue_redraw()

func get_targets() -> Array:
	var overlapping_bodies: Array = get_overlapping_bodies()
	var valid_targets: Array = []
	
	for body in overlapping_bodies:
		if body is Combatant:
			valid_targets.append(body)

	return valid_targets
	

extends Node2D

@export var color: Color = Color(0.2, 0.5, 1.0, 0.565)
@export var line_width: float = 1
@export var fill: bool = false

var radius: int = 0

func _draw() -> void:
	if fill:
		draw_circle(Vector2.ZERO, radius, color)
	
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, color, line_width)

func setup(new_radius: int, fill_in: bool = false) -> void:
	radius = new_radius
	fill = fill_in
	queue_redraw()

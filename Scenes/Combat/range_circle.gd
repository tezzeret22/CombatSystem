extends Node2D

@export var color: Color = Color.BLACK
@export var line_width: float = 1

var radius: int = 0

func _draw() -> void:
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, color, line_width)

func setup(movement_range: int) -> void:
	radius = movement_range
	queue_redraw()

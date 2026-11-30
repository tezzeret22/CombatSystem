extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	
#Calculate the average position of all combatants in the battle. 
func position_arena(combatants: Array):
	var box = Rect2(combatants[0].global_position, Vector2.ZERO)
	
	for combatant in combatants:
		box.expand(combatant.global_position)
	
	global_position = box.get_center()
	

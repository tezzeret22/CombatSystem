extends Combatant
class_name Player

enum State {OVERWORLD, COMBAT_MOVE, COMBAT_IDLE}

@export var walk_speed: int = 10
@export var combat_movement_range: int = 25

var turn_start_position: Vector2 = Vector2.ZERO
var state: State = State.OVERWORLD

func _physics_process(delta: float) -> void:
	match state:
		State.OVERWORLD:
			move_overworld()
		State.COMBAT_MOVE:
			move_combat()
		State.COMBAT_IDLE:
			pass
	move_and_slide()

func move_overworld() -> void:
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * walk_speed
	
func move_combat():
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var vector_from_start: Vector2 = global_position - turn_start_position
	
	global_position = turn_start_position + (vector_from_start).limit_length(combat_movement_range)
	velocity = direction * walk_speed
	
	
func set_animation():
	if abs(velocity.x) > 0 or abs(velocity.y) > 0:
		$AnimationPlayer.play("RESET")
	else:
		$AnimationPlayer.play("idle")
	
func die() -> void:
	is_dead = true
	$AnimationPlayer.play("die")
	await $AnimationPlayer.animation_finished
	print("YOU DIED")

#Create an array of enemies that are close enough to the player to be in the combat.
func get_nearby_enemies() -> Array:
	var nearby_bodies: Array = $EnemyDetectionArea2D.get_overlapping_bodies()
	var nearby_enemies: Array = []
	
	for body in nearby_bodies:
		if body.is_in_group("enemy"):
			nearby_enemies.append(body)

	return nearby_enemies

func set_overworld_state() -> void:
	state = State.OVERWORLD

func set_combat_idle_state() -> void:
	state = State.COMBAT_IDLE
	velocity = Vector2.ZERO

func set_combat_move_state() -> void:
	state = State.COMBAT_MOVE

func _on_detection_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		CombatManager.start_combat(self, body)
		

extends Combatant

enum State {OVERWORLD, COMBAT_MOVE, COMBAT_IDLE}

var state: State = State.OVERWORLD
var direction: Vector2 = Vector2.ZERO
var target: Combatant = null
var attack: Attack = null
var start_turn_position: Vector2 = Vector2.ZERO

signal stop_moving()

func _physics_process(delta: float) -> void:
	match state:
		State.OVERWORLD:
			pass
		State.COMBAT_MOVE:
			combat_move()
		State.COMBAT_IDLE:
			pass
	
	move_and_slide()

func select_action() -> Attack:
	return attacks.pick_random()

func select_target(valid_targets: Array[Combatant]) -> Combatant:
	return valid_targets.pick_random()

func combat_move():
	var direction = global_position.direction_to(target.global_position)
	velocity = walk_speed * direction
	print("Direction: ", direction)
	print("Velocity: ", velocity)
	match attack.range_type:
		Attack.RangeType.MELEE:
			if global_position.distance_to(target.global_position) < melee_attack_range or global_position.distance_to(start_turn_position) >= combat_movement_range:
				print("Hit melee, setting velocity to 0")
				velocity = Vector2.ZERO
				stop_moving.emit()
			
		Attack.RangeType.RANGED:
			if global_position.distance_to(target.global_position) < ranged_attack_range or global_position.distance_to(start_turn_position) >= combat_movement_range:
				print("Hit ranged, setting velocity to 0")
				velocity = Vector2.ZERO
				stop_moving.emit()
			
func set_combat_move_state(new_target: Combatant, new_attack: Attack):
	print("Combat move state")
	state = State.COMBAT_MOVE
	target = new_target
	attack = new_attack
	start_turn_position = global_position
	
func set_combat_idle_state():
	print("Combat idle state")
	state = State.COMBAT_IDLE
	
func set_overworld_state():
	state = State.OVERWORLD

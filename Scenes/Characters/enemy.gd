extends Combatant

enum State {OVERWORLD, COMBAT_MOVE, COMBAT_IDLE}


func select_action() -> Attack:
	return attacks.pick_random()

func select_target(valid_targets: Array[Combatant]) -> Array[Combatant]:
	return valid_targets.pick_random()

func move(target: Combatant, attack: Attack):
	var direction: Vector2 = global_position.direction_to(target.global_position)
	
	match attack.RangeType:
		Attack.RangeType.MELEE:
			while global_position.distance_to(target.global_position) < melee_attack_range:
				velocity = direction  * walk_speed
			velocity = Vector2.ZERO
			
		Attack.RangeType.RANGED:
			while global_position.distance_to(target.global_position) < ranged_attack_range:
				velocity = direction * walk_speed
			velocity = Vector2.ZERO

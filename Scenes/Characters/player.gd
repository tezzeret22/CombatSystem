extends Combatant

@export var walk_speed: int = 10
@export var test_target: CharacterBody2D = null
@export var combat_movement_range: int = 25
@export var melee_attack_range: int = 25
@export var ranged_attack_range: int = 200

var turn_start_position: Vector2 = Vector2.ZERO
var combat_state: bool = false
var overworld_state: bool = true
var action_select_phase: bool = false

func _physics_process(delta: float) -> void:
	#The character has 2 states, combat state and overworld state.
	if in_combat: 
		if action_select_phase:
			move_combat()
	
	elif overworld_state:
		move_overworld()
		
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

func _on_detection_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		CombatManager.start_combat(self, body)
		

extends Combatant

@export var walk_speed: int = 10
@export var test_target: CharacterBody2D = null
@export var combat_movement_range: int = 50

func _physics_process(delta: float) -> void:
	if in_combat:
		move_combat()
		move_and_slide()
		return
	
	move_overworld()
	move_and_slide()

func move_overworld() -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	velocity = direction * walk_speed
	
func move_combat():
	var direction = Input.get_vector("left", "right", "up", "down")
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

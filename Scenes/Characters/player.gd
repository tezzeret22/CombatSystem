extends Combatant

@export var walk_speed: int = 10
@export var test_target: CharacterBody2D = null

func _physics_process(delta: float) -> void:
	if in_combat:
		move_and_slide()
		return
	
	move()
	move_and_slide()

func move() -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	velocity = direction * walk_speed
	
	
func die() -> void:
	is_dead = true
	$AnimationPlayer.play("die")
	await $AnimationPlayer.animation_finished
	print("YOU DIED")
	await get_tree().create_timer(0.5).timeout
	get_tree().reload_current_scene()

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

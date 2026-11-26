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

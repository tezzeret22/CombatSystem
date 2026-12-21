extends Node2D


@export var success_radius: int = 50
@export var max_radius: int = 100 #The max distance the crosshair can start from the enemy
@export var max_crosshair_number: int = 3 #The max number of crosshairs that swoop in
@export var crosshair_tween_time: float = 1.0

var outcome: int = 0
var target = null
var action_pressed: bool = false
var crosshair_number: int = 0
var crosshair_tween: Tween = null


signal qte_outcome(outcome:int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	crosshair_number = 0
	action_pressed = false
	target = null
	outcome = 0

func _unhandled_input(event: InputEvent) -> void:
	
	if action_pressed or not event.is_action_pressed("action"):
		return
	
	var distance_to_target: float = $Sprite2D.global_position.distance_to(target.global_position)
	var in_success_area: bool = distance_to_target < success_radius
	
	if event.is_action_pressed("action") and not in_success_area:
		fail_qte()
	
	if event.is_action_pressed("action") and in_success_area:
		pass_qte()
		
	if crosshair_number >= max_crosshair_number:
		end_qte()
		return
	
	start_crosshair()
	
func start_crosshair():
	#Protect against and empty crosshair_tween
	if crosshair_tween:
		crosshair_tween.kill()
	
	crosshair_number += 1
	
	action_pressed = false
	
	var random_angle = randf() * TAU
	var start_position: Vector2 = Vector2.from_angle(random_angle) * max_radius
	
	$Sprite2D.global_position = target.global_position + start_position
	var end_position: Vector2 = target.global_position - start_position
	
	crosshair_tween = create_tween()
	crosshair_tween.finished.connect(_on_crosshair_missed)
	crosshair_tween.set_trans(Tween.TRANS_LINEAR)
	crosshair_tween.tween_property($Sprite2D, "global_position", end_position, crosshair_tween_time)
	
	
func start_qte(current_player ,current_target):
	target = current_target[0]
	start_crosshair()

func pass_qte():
	print("QTE Passed")
	outcome += 1
	action_pressed = true
	
func fail_qte():
	print("QTE Failed")
	crosshair_tween.kill()

func end_qte():
	action_pressed = true
	crosshair_tween.kill()
	qte_outcome.emit(outcome)
	
func _on_crosshair_missed():
	if crosshair_number >= max_crosshair_number:
		end_qte()
		return
	fail_qte()
	start_crosshair()

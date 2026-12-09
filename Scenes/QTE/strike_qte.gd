extends Node2D

var success_area_start: float = 0
var success_area_end: float = 0
var action_pressed: bool = false

var outcome: int = 0

@export var edge_padding: int = 0

signal qte_outcome(outcome:int)

func _ready() -> void:
	action_pressed = false
	set_success_area()

func _unhandled_input(event: InputEvent) -> void:
	
	if action_pressed:
		return
	
	
	var arrow_position_x = $ArrowSprite.position.x
	var arrow_in_success_area: bool = arrow_position_x > success_area_start and  arrow_position_x < success_area_end
	
	if event.is_action_pressed("action") and not arrow_in_success_area:
		print("QTE Failed")
		action_pressed = true
		$AnimationPlayer.pause()
		qte_outcome.emit(outcome)
		return
	
	if event.is_action_pressed("action") and arrow_in_success_area:
		print("QTE Passed")
		outcome += 1
		qte_outcome.emit(outcome)
		action_pressed = true
		$AnimationPlayer.pause()

func set_success_area():
	var bar_sprite_rect: Rect2 = $BarSprite.transform * $BarSprite.get_rect()
	var green_bar_rect: Rect2 = $GreenBarSprite.transform * $GreenBarSprite.get_rect()
	var min_position: float = bar_sprite_rect.position.x - green_bar_rect.position.x + edge_padding
	var max_position: float = bar_sprite_rect.end.x - green_bar_rect.end.x - edge_padding
	
	var random_position = randf_range(min_position, max_position)

	$GreenBarSprite.position.x = random_position
	
	green_bar_rect = $GreenBarSprite.transform * $GreenBarSprite.get_rect()
	success_area_start = green_bar_rect.position.x
	success_area_end = green_bar_rect.end.x

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if action_pressed:
		return
	action_pressed = true
	qte_outcome.emit(outcome)
	
func start_qte(current_player ,current_target):
	global_position = current_player.get_node("QteMarker").global_position
	$AnimationPlayer.play("move_arrow")

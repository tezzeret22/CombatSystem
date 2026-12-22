extends CanvasLayer

class_name CombatUI

#Combat state enum
enum State {NONE, ACTION_SELECT, SELECT_ONE_TARGET, CONFIRM_TARGET, PLACE_AREA}

#Variable to adjust the state of battle ui
var selected_target: int = 0
var state: State = State.NONE
var target_list: Array = []
var area_selector = null
var valid_targets: Array[Combatant] = []

signal action_selected(action: Attack)
signal targets_selected(targets: Array, cancelled: bool)
signal action_focused(action: Attack)
signal action_unfocused

const ACTION_BUTTON = preload("res://Scenes/Combat/action_button.tscn")
const AREA_SELECTER = preload("res://Scenes/Combat/area_selector.tscn")

func _ready() -> void:
	print("combat is geting ready")
	self.visible = false
	CombatManager.register_ui(self)
	set_physics_process(false)
	

#Set up the combat ui
#Populate all the buttons and labels with the proper attacks.
func setup_combat_ui(player_attacks: Array[Attack]):
	for attack in player_attacks:
		var button: Button = ACTION_BUTTON.instantiate()
		button.disabled = false
		button.focus_entered.connect(action_focused.emit.bind(attack))
		button.focus_exited.connect(action_unfocused.emit)
		button.focus_mode = Control.FOCUS_ALL
		button.pressed.connect(_on_action_button_pressed.bind(attack))
		button.text = attack.name
		%ActionList.add_child(button)

func _unhandled_input(event: InputEvent) -> void:
	match state:
		State.SELECT_ONE_TARGET:
			single_target_select(event)
			confirm_target(event)
			cancel_selection(event)
		State.CONFIRM_TARGET:
			confirm_target(event)
			cancel_selection(event)
		State.PLACE_AREA:
			confirm_target(event)
			cancel_selection(event)
			

func _physics_process(delta: float) -> void:
	match state:
		State.PLACE_AREA:
			update_area_selector(delta)

func start_action_select_phase():
	state = State.ACTION_SELECT
	var action_buttons: Array = %ActionList.get_children()
	for button in action_buttons:
		button.disabled = false
		button.focus_mode = Control.FOCUS_ALL
	
	%ActionList.get_child(0).grab_focus()
	
func end_action_select_phase():
	state = State.NONE
	
	var action_buttons: Array = %ActionList.get_children()
	for button in action_buttons:
		button.disabled = true
		button.focus_mode = Control.FOCUS_NONE
	
	get_viewport().gui_release_focus()

func end_target_select():
	state = State.NONE
	target_list = []
	valid_targets = []
	if area_selector:
		area_selector.queue_free()
		area_selector = null
	set_physics_process(false)

func cleanup_combat_ui():
	selected_target = 0
	for button in %ActionList.get_children():
		%ActionList.remove_child(button)
		button.queue_free()
	
func _on_action_button_pressed(action) -> void:
	action_selected.emit(action)
	
func single_target_select(event):
	if event.is_action_pressed("menu_right"):
		valid_targets[selected_target].modulate = Color.WHITE
		selected_target = (selected_target + 1) % valid_targets.size()
		valid_targets[selected_target].modulate = Color.YELLOW
		target_list = [valid_targets[selected_target]]
	
	elif event.is_action_pressed("menu_left"):
		valid_targets[selected_target].modulate = Color.WHITE
		selected_target = wrapi(selected_target - 1, 0, valid_targets.size())
		valid_targets[selected_target].modulate = Color.YELLOW
		target_list = [valid_targets[selected_target]]
	
		
func confirm_target(event: InputEvent):
	if event.is_action_pressed("action"):
		for target in valid_targets:
			target.modulate = Color.WHITE
		targets_selected.emit(target_list, false)
		
func update_area_selector(delta: float):
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	area_selector.move(direction, delta)
	
	for target in target_list:
		target.modulate = Color.WHITE
	
	target_list = []
	for body in area_selector.get_targets():
		if valid_targets.has(body):
			target_list.append(body)

	for target in target_list:
			target.modulate = Color.YELLOW

func setup_single_target(new_valid_targets):
	print("select a single target")
	state = State.SELECT_ONE_TARGET
	valid_targets = new_valid_targets
	selected_target = 0
	valid_targets[selected_target].modulate = Color.YELLOW
	target_list = [valid_targets[selected_target]]

func setup_all_target(new_valid_targets):
	print("All Targets Selected")
	state = State.CONFIRM_TARGET
	valid_targets = new_valid_targets
	target_list = valid_targets.duplicate()
	
	for target in valid_targets:
		target.modulate = Color.YELLOW
		
func setup_area_target(parent: Node2D, radius: int, leash_range: int, center: Vector2, new_valid_targets: Array[Combatant]):
	print("Select an Area to attack")
	state = State.PLACE_AREA
	area_selector = AREA_SELECTER.instantiate()
	parent.add_child(area_selector)
	area_selector.setup(radius, leash_range, center)
	valid_targets = new_valid_targets
	set_physics_process(true)
	
func cancel_selection(event: InputEvent) -> void:
	if event.is_action_pressed("cancel"):
		for target in valid_targets:
			target.modulate = Color.WHITE
		targets_selected.emit(valid_targets, true)

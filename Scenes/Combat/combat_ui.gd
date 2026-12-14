extends CanvasLayer

#Variable to adjust the state of battle ui
var selected_action: int = 0
var selected_enemy: int = 0
var player_action: Attack = null

var in_action_select_phase: bool = false
var in_target_select_phase: bool = false

var enemies: Array = []
var enemies_in_range: Array = []
var player: CharacterBody2D = null

signal action_selected(action: Attack)
signal enemies_selected(targets: Array)

const ACTION_BUTTON = preload("res://Scenes/Combat/action_button.tscn")

func _ready() -> void:
	print("combat is geting ready")
	self.visible = false
	CombatManager.combat_ui = self
	

#Set up the combat ui
#Populate all the buttons and labels with the proper attacks.
func setup_combat_ui():
	#Set each action button to bind to the specific attack they are portraying. Replace this with a for loop.
	for attack in player.attacks:
		var button: Button = ACTION_BUTTON.instantiate()
		button.disabled = false
		button.focus_mode = Control.FOCUS_ALL
		button.pressed.connect(_on_action_button_pressed.bind(attack))
		button.text = attack.name
		%ActionList.add_child(button)

func _unhandled_input(event: InputEvent) -> void:
	if in_target_select_phase:
		print("in target select phase")
		match player_action.targeting_type:
			Attack.TargetingType.SINGLE:
				single_target_select(event)
			Attack.TargetingType.ALL:
				all_target_select(event)
		
func start_action_select_phase():
	in_action_select_phase = true
	var action_buttons: Array = %ActionList.get_children()
	for button in action_buttons:
		button.disabled = false
		button.focus_mode = Control.FOCUS_ALL
	
	%ActionList.get_child(0).grab_focus()
	
func end_action_select_phase():
	in_action_select_phase = false
	
	var action_buttons: Array = %ActionList.get_children()
	for button in action_buttons:
		button.disabled = true
		button.focus_mode = Control.FOCUS_NONE
	
	get_viewport().gui_release_focus()

func end_target_select_phase():
	in_target_select_phase = false
	enemies_in_range = []

func start_target_select_phase(action: Attack):
	in_target_select_phase = true
	player_action = action
	selected_enemy = 0
	
	#Highlight changes based on targeting type
	#Skip over the dead enemies
	while enemies_in_range[selected_enemy].is_dead:
		selected_enemy = (selected_enemy + 1) % enemies_in_range.size()	
	
	enemies_in_range[selected_enemy].modulate = Color.YELLOW

func cleanup_combat_ui():
	selected_enemy = 0
	for button in %ActionList.get_children():
		%ActionList.remove_child(button)
		button.queue_free()
	
func _on_action_button_pressed(action) -> void:
	action_selected.emit(action)
	
func single_target_select(event):
	print("select a single target")
	if event.is_action_pressed("menu_right"):
		enemies_in_range[selected_enemy].modulate = Color.WHITE
		selected_enemy = (selected_enemy + 1) % enemies_in_range.size()
	
		#Skip over the dead enemies
		while enemies_in_range[selected_enemy].is_dead:
			selected_enemy = (selected_enemy + 1) % enemies_in_range.size()

		enemies_in_range[selected_enemy].modulate = Color.YELLOW
	
	elif event.is_action_pressed("menu_left"):
		enemies_in_range[selected_enemy].modulate = Color.WHITE
		selected_enemy = wrapi(selected_enemy - 1, 0, enemies_in_range.size())
		
		#Skip over the dead enemies
		while enemies_in_range[selected_enemy].is_dead:
			selected_enemy = wrapi(selected_enemy - 1, 0, enemies_in_range.size())

		enemies_in_range[selected_enemy].modulate = Color.YELLOW
	
	elif event.is_action_pressed("action"):
		enemies_in_range[selected_enemy].modulate = Color.WHITE
		var selected_enemy_array: Array = [enemies_in_range[selected_enemy]]
		enemies_selected.emit(selected_enemy_array)
		
func all_target_select(event):
	for enemy in enemies_in_range:
		enemy.modulate = Color.YELLOW
	
	if event.is_action_pressed("action"):
		for enemy in enemies_in_range:
			enemy.modulate = Color.WHITE
		enemies_selected.emit(enemies_in_range)
		
		
		

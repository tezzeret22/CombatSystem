extends Node

#==========================================
#Combat Manager (autoload)
#This sets the flow of combat. Changes the state of various individuals.
#Handles the win and lose conditions
#==========================================

#Combat State Variabls
var in_combat: bool = false
var combat_ui = null #The UI will register itself on load

#Entinties in combat
var player: Player = null
var allies: Array = []
var enemies: Array = []
var combatants: Array = []

#Packed Scenes
const ARENA_SCENE: PackedScene = preload("res://Scenes/Combat/Arena/arena.tscn")
const CIRCLE: PackedScene = preload("res://Scenes/Combat/range_circle.tscn")
var current_arena: Node2D = null
var player_movement_circle = null
var range_circle = null


#Functionto run when player collides with an enemy, that sets up all things that combat needs
func start_combat(current_player: Player, enemy_contacted: Combatant) -> void:
	#Only run once in case the signal gets sent again
	if in_combat:
		return
		
	player = current_player
	enemies = player.get_nearby_enemies()
	
	combatants = [player] + enemies
	current_arena = ARENA_SCENE.instantiate()
	get_tree().current_scene.add_child(current_arena)
	current_arena.position_arena(combatants)
	
	#Set the state to combat for all entities
	in_combat = true
	player.set_combat_idle_state()
	for enemy in enemies:
		enemy.in_combat = true
	
	combat_ui.visible = true
	
	combat_ui.setup_combat_ui(player.attacks)
	
	await move_combatants_apart (enemy_contacted)
	#player.turn_start_position = player.global_position
	run_combat()

#This is the main state flow of combate, it switches whos turn it is and calls the proper functions.
func run_combat():
	while in_combat:
		await player_turn()
		
		#Win Condition Check
		if all_enemies_dead():
			await win_combat()
			return
		
		for enemy in enemies:
			await enemy_turn(enemy)
			if player.is_dead:
				await lose_combat()
				return
	
	
func player_turn():
	print("Player's Turn")
	
	var selected_action: Attack = null
	var selected_target: Array = []
	var cancel_attack: bool = true
	player.turn_start_position = player.global_position
	
	while cancel_attack:
		begin_player_movement()
		cancel_attack = false
		
		
		var valid_action: bool = false
		selected_action = null
		var valid_targets: Array[Combatant] = []
		
		while not valid_action:
			selected_action = await choose_action()
			for combatant in combatants:
				if is_valid_target(player, combatant, selected_action):
					valid_targets.append(combatant)
					valid_action = true
			
		end_player_movement()
		var choose_target_return = await choose_target(selected_action, valid_targets)
		selected_target = choose_target_return[0]
		cancel_attack = choose_target_return[1]
		
	
	await selected_action.execute(player, selected_target)
	
	
func enemy_turn(enemy):
	if enemy.is_dead:
		return
	
	print("Enemies Turn")
	
	var selected_action: Attack = await enemy.select_action()
	print("action selected: ", selected_action.name)
	var valid_action: bool = false
	var valid_targets: Array[Combatant] = []
	
	for combatant in combatants:
		if is_valid_target(enemy, combatant, selected_action):
			print("Target is valid")
			valid_targets.append(combatant)
			valid_action = true
	if not valid_action:
		enemy.set_combat_move_state(player, selected_action)
		await enemy.stop_moving
		enemy.set_combat_idle_state()
		return
	
	var action_target = await enemy.select_target(valid_targets)
	print("Target Selected: ", action_target)
	enemy.set_combat_move_state(action_target, selected_action)
	await enemy.stop_moving
	enemy.set_combat_idle_state()
	await selected_action.execute(enemy, [action_target])

#Move the player and the enemy it contacted apart.
#This will change in the future
func move_combatants_apart(enemy_contacted) -> void:
	for enemy in enemies:
		enemy.velocity = Vector2.ZERO
		
	var seperation: Vector2 = player.global_position.direction_to(enemy_contacted.global_position)
	player.velocity = seperation * -20
	enemy_contacted.velocity = seperation * 20
	await get_tree().create_timer(0.8).timeout
	player.velocity = Vector2.ZERO
	enemy_contacted.velocity = Vector2.ZERO
	
func all_enemies_dead() -> bool:
	for enemy in enemies:
		if not enemy.is_dead:
			return false
	return true

func win_combat() -> void:
	print("You won!")
	# Rewards, XP, etc. later.
	cleanup_combat()
	
func lose_combat() -> void:
	print("You Lose!")
	await cleanup_combat()
	await get_tree().create_timer(0.5).timeout
	get_tree().reload_current_scene()
	
func cleanup_combat() -> void:
	if not player.is_dead:
		player.set_overworld_state()
	player = null
	
	current_arena.queue_free()
	current_arena = null
	
	for enemy in enemies:
		enemy.in_combat = false
	enemies = []
	combatants = []

	combat_ui.visible = false
	in_combat = false
	
	combat_ui.cleanup_combat_ui()

#This sets the proper player state to be able to move around the arena.
func begin_player_movement() -> void:
	player.set_combat_move_state()

	#Draw a circle based on how far the player can move.
	player_movement_circle = CIRCLE.instantiate()
	player_movement_circle.setup(player.combat_movement_range)
	player_movement_circle.global_position = player.turn_start_position
	add_child(player_movement_circle)

func end_player_movement() -> void:
	player_movement_circle.queue_free()
	player.set_combat_idle_state()


func choose_action() -> Attack:
	combat_ui.start_action_select_phase()
	var player_action: Attack = null
	player_action = await combat_ui.action_selected
	combat_ui.end_action_select_phase()
	return player_action

#Figure out the targeting type and set up the UI to show the targets of that targeting type
func choose_target(player_action: Attack, target_list: Array[Combatant]) -> Array:
	match player_action.targeting_type:
		Attack.TargetingType.SINGLE:
			combat_ui.setup_single_target(target_list)
		Attack.TargetingType.ALL:
			combat_ui.setup_all_target(target_list)
		Attack.TargetingType.AREA:
			combat_ui.setup_area_target(current_arena, player_action.area_radius, player.ranged_attack_range, player.global_position, target_list)
		_:
			print("No valid targeting Type")
	var choose_target_return: Array = await combat_ui.targets_selected
	combat_ui.end_target_select()
	return choose_target_return

#Checks if the target is able to be targeted.
#Returns a bool of if the target is valid
func is_valid_target(user: Combatant, target: Combatant, attack: Attack) -> bool:
	var same_side: bool = user.faction == target.faction
	var distance_to_target: float = user.global_position.distance_to(target.global_position)
	var attack_range: float = 0.0
	
	if attack.targets_dead != target.is_dead:
		return false
		
	match attack.valid_target:
		Attack.ValidTarget.ENEMY:
			if same_side:
				return false
		Attack.ValidTarget.ALLY:
			if not same_side:
				return false
		Attack.ValidTarget.ANY:
			pass
		Attack.ValidTarget.SELF:
			if user != target:
				return false
		_:
			push_warning("Valid Target Type not found")
	
	
	#Area attacks don't need to check range:
	if attack.targeting_type == Attack.TargetingType.AREA:
		return true
	#Check if the target is in range
	#Get attack range
	match attack.range_type:
		Attack.RangeType.MELEE:
			attack_range = user.melee_attack_range
		Attack.RangeType.RANGED:
			attack_range = user.ranged_attack_range
		_:
			push_warning("range_type not found")
	
	var in_range = distance_to_target < attack_range
	#If the user is an enemy then add combat_movement_range to distance check
	#Enemies select action and target before moving so this accounts for the extra distance they have
	if user.is_in_group("enemy"):
		in_range = distance_to_target < (attack_range + user.combat_movement_range)
		
	if not in_range:
		return false
	
	return true
	
func show_range_preview(attack: Attack) -> void:
	range_circle = CIRCLE.instantiate()
	match attack.range_type:
		Attack.RangeType.MELEE:
			range_circle.setup(player.melee_attack_range, true)
		Attack.RangeType.RANGED:
			range_circle.setup(player.ranged_attack_range, true)
	#range_circle.global_position = player.global_position
	player.add_child(range_circle)
	
func hide_range_preview() -> void:
	range_circle.queue_free()
	
func register_ui(ui):
	combat_ui = ui
	combat_ui.action_focused.connect(show_range_preview)
	combat_ui.action_unfocused.connect(hide_range_preview)
	
	
	

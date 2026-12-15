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
var player: CharacterBody2D = null
var enemies: Array = []

#Packed Scenes
const ARENA_SCENE: PackedScene = preload("res://Scenes/Combat/Arena/arena.tscn")
const CIRCLE: PackedScene = preload("res://Scenes/Combat/range_circle.tscn")
var current_arena: Node2D = null
var player_movement_circle = null
var targets_in_range: Array = []


#Functionto run when player collides with an enemy, that sets up all things that combat needs
func start_combat(current_player: CharacterBody2D, enemy_contacted: CharacterBody2D) -> void:
	#Only run once in case the signal gets sent again
	if in_combat:
		return
		
	player = current_player
	enemies = player.get_nearby_enemies()
	
	var combatants: Array = [player] + enemies
	current_arena = ARENA_SCENE.instantiate()
	get_tree().current_scene.add_child(current_arena)
	current_arena.position_arena(combatants)
	
	#Set the state to combat for all entities
	in_combat = true
	player.in_combat = true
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
	begin_player_movement()
	var selected_action: Attack = await choose_action()
	end_player_movement()
	var selected_target: Array = await choose_target(selected_action)
	await selected_action.execute(player, selected_target)
	
	
func enemy_turn(enemy):
	if enemy.is_dead:
		return
	
	var action_selected: Attack = enemy.attacks[0]
	var action_target = [player] 
	await action_selected.execute(enemy, action_target)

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
	player.in_combat = false
	player = null
	
	current_arena.queue_free()
	current_arena = null
	
	for enemy in enemies:
		enemy.in_combat = false
	enemies = []

	combat_ui.visible = false
	in_combat = false
	
	combat_ui.cleanup_combat_ui()
	
func get_targets_in_range(attack: Attack) -> Array:
	var enemies_in_range: Array = []
	var attack_range: float = 0.0
	match attack.range_type:
		Attack.RangeType.MELEE:
			attack_range = player.melee_attack_range
		Attack.RangeType.RANGED:
			attack_range = player.ranged_attack_range
		_:
			print("range_type not found")
			
	for enemy in enemies:
		if player.global_position.distance_to(enemy.global_position) <= attack_range and not enemy.is_dead:
			enemies_in_range.append(enemy)
					
	return enemies_in_range

func begin_player_movement() -> void:
	player.turn_start_position = player.global_position
	player.action_select_phase = true

	#Draw a circle based on how far the player can move.
	player_movement_circle = CIRCLE.instantiate()
	player_movement_circle.setup(player.combat_movement_range)
	player_movement_circle.global_position = player.turn_start_position
	add_child(player_movement_circle)

func end_player_movement() -> void:
	player_movement_circle.queue_free()
	player.action_select_phase = false
	player.velocity = Vector2.ZERO

func choose_action() -> Attack:
	combat_ui.start_action_select_phase()

	targets_in_range = []
	var valid_targets: bool = false
	var player_action: Attack = null

	while not valid_targets:
		#Wait for the signal from the battle_ui to continue
		player_action = await combat_ui.action_selected

		targets_in_range = get_targets_in_range(player_action)

		if targets_in_range.size() > 0:
			valid_targets = true
		else:
			print("No valid targets")

	combat_ui.end_action_select_phase()
	return player_action
			
func choose_target(player_action: Attack) -> Array:
	match player_action.targeting_type:
		Attack.TargetingType.SINGLE:
			combat_ui.setup_single_target(targets_in_range)
		Attack.TargetingType.ALL:
			combat_ui.setup_all_target(targets_in_range)
		Attack.TargetingType.AREA:
			combat_ui.setup_area_target(current_arena, 50, player.ranged_attack_range, player.global_position)
		_:
			print("No valid targeting Type")
	var selected_target: Array = await combat_ui.targets_selected
	combat_ui.end_target_select()
	return selected_target

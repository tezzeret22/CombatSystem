extends CharacterBody2D
class_name Combatant

#===============================
# Combatant Class Sript
# This script holds everything that is shared between all entities in a combat.
#===============================

#This describes who is allied with each other. It will help decide who attacks can hit.
enum Faction {PLAYER_SIDE, ENEMY_SIDE, NUETRAL}

#Main Stat Block
@export var max_hp: int = 1
@export var max_strength: int = 1
@export var max_fp: int = 1
@export var attacks: Array[Attack] = []
@export var melee_attack_range: int = 50
@export var ranged_attack_range: int = 200
@export var walk_speed: int = 10
@export var combat_movement_range: int = 25

@export var faction: Faction = Faction.NUETRAL

#State of the character
var in_combat: bool = false #Should be false in a real game
var is_dead: bool = false

#Current stats
var current_hp: int = 1
var current_fp = 1
var current_strength = 1

@onready var sprite_animation: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	current_hp = max_hp
	current_fp = max_fp
	current_strength = max_strength

	$AnimationPlayer.animation_finished.connect(_on_animation_finished)
	$AnimationPlayer.play("idle")

func take_damage(damage: int) -> void:
	if is_dead:
		return
	
	current_hp -= damage
	current_hp = clamp(current_hp, 0, max_hp)
	
	print("You took ", damage, " damage")
	print("Your HP is ", current_hp)
	
	await play_hurt_animation()
	
	if current_hp <= 0:
		await die()
		return

func heal(heal_amount: int) -> void:
	if is_dead:
		return
	
	current_hp += heal_amount
	current_hp = clampi(current_hp, 0, max_hp)
	

func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	
	sprite_animation.play("die")
	await sprite_animation.animation_finished
	
	print("You are dead")
	
	#Disable everything on the dead character.
	$CollisionShape2D.set_deferred("disabled", true)
	
func play_hurt_animation() -> void:
	sprite_animation.play("hurt")
	await sprite_animation.animation_finished

func play_attack_animation(animation_name: String) -> void:
	sprite_animation.play(animation_name)
	await sprite_animation.animation_finished
	
	
func _on_animation_finished(anim_name: StringName) -> void:
	print("Animation Finished")
	if is_dead:
		print("is dead 1")
		return
		
	$AnimationPlayer.play("idle")

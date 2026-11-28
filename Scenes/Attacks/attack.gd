extends Resource
class_name Attack

#=====================
#Base attack resource for all attacks.
#The full data for the attack will be housed in the resource. So it calls the proper functions of the character. 
#=====================

#SINGLE = player chooses one enemy
#ALL = Every enemy
enum TargetingType {SINGLE, ALL, SELF}

@export var name: String = ""
@export var animation_name: String = ""
@export var targeting_type: TargetingType = TargetingType.SINGLE
@export var power: float = 1

#This is the one and done function that runs the whole attack sequence
func execute(user, targets: Array) -> void:
	await user.play_attack_animation(animation_name)
	for target in targets:
		await target.take_damage(user.current_strength * power)

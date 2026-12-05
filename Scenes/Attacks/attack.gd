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
@export var qte_scene: PackedScene = null

#This is the one and done function that runs the whole attack sequence
func execute(user, targets: Array) -> void:
	#Run the QTE first if there is one
	if qte_scene and user.is_in_group("player"):
		var qte = qte_scene.instantiate()
		user.add_child(qte)
		var qte_outcome: bool = await qte.qte_outcome
		qte.queue_free()
		
		var power_multiplier: float = 1.0
		if qte_outcome:
			power_multiplier = 1.0
		else:
			power_multiplier = 0.0
		
	await user.play_attack_animation(animation_name)
	for target in targets:
		await target.take_damage(user.current_strength * power)

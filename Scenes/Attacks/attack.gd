extends Resource
class_name Attack

#=====================
#Base attack resource for all attacks.
#The full data for the attack will be housed in the resource. So it calls the proper functions of the character. 
#=====================

enum TargetingType {SINGLE, ALL, AREA}
enum RangeType {MELEE, RANGED}
enum ValidTarget {ENEMY, ALLY, SELF, ANY}

@export var name: String = ""
@export var animation_name: String = ""
@export var targeting_type: TargetingType = TargetingType.SINGLE
@export var power: float = 1.0
@export var qte_scene: PackedScene = null
@export var range_type: RangeType = RangeType.MELEE
@export var valid_target: ValidTarget = ValidTarget.ENEMY
@export var targets_dead: bool = false
@export var area_radius: int = 0

#This is the one and done function that runs the whole attack sequence
func execute(user, targets: Array) -> void:
	#Run the QTE first if there is one
	var power_multiplier: float = 1.0
	if qte_scene and user.is_in_group("player"):
		var qte = qte_scene.instantiate()
		user.add_child(qte)
		qte.start_qte(user, targets)
		power_multiplier = await qte.qte_outcome
		qte.queue_free()
		
	if power_multiplier < 1.0:
			await user.play_attack_animation("fail")
	else:
		await user.play_attack_animation(animation_name)
	for target in targets:
		await target.take_damage(user.current_strength * power * power_multiplier)

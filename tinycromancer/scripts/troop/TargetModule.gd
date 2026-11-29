class_name TargetModule extends Area2D

enum CRITERIA {
	CLOSEST,
	LOWEST,
	FURTHEST
}

@export var detection_range : int
@export var faction_targeted : CombatManager.FACTIONS
@export var targeting_criteria : CRITERIA
var troop : Troop
var shape: CircleShape2D
var troops_in_detection_range : Array[Troop]
var max_distance_to_target = 300
var has_attack_target : bool
var target : Troop

func setup():
	shape = $CollisionShape2D.shape
	shape.radius = detection_range
	body_entered.connect(on_body_entered)
	body_exited.connect(on_body_exited)
	troop = get_parent()
	match (troop.faction):
		CombatManager.FACTIONS.ALLIES: 
			collision_mask = 2
		CombatManager.FACTIONS.ENEMIES: 
			collision_mask = 3

func check_target():
	if target == null || target.is_dead() || target.is_marked_as_dead() || (has_attack_target && is_target_to_far()):
		if is_potential_targets_in_detection_range():
			target = get_closest_target()
			has_attack_target = false
		else:
			target = define_target()
			has_attack_target = true
		if target == null: return
		
		troop.movement_module.reset(target)

func on_body_entered(troop_entered: Node2D):
	troops_in_detection_range.append(troop_entered)
	if !has_attack_target:
		target = define_target()
		has_attack_target = true

func on_body_exited(troop_exited: Node2D):
	troops_in_detection_range.erase(troop_exited)

func is_potential_targets_in_detection_range():
	var temp_troops_in_detection_range = troops_in_detection_range
	for t in temp_troops_in_detection_range:
		if t.is_dead():
			troops_in_detection_range.erase(t)
		else:
			return true
	return false

func define_target() -> Troop:
	match targeting_criteria:
		CRITERIA.CLOSEST:
			get_closest_target()
		CRITERIA.LOWEST:
			get_lowest_target()
		CRITERIA.FURTHEST:
			get_furthest_target()
	return null
	
func is_target_to_far() -> bool:
	var distance_to_target = troop.global_position.distance_to(target.global_position)
	return distance_to_target <= max_distance_to_target


## target criteria function : 
func get_closest_target() -> Troop:
	var potential_targets = CombatManager.instance.get_alive_troop_from_faction(faction_targeted)
	if potential_targets.is_empty(): return null
	
	var distance = 10000.0
	var current_target = null;
	for potential_target in potential_targets:
		var distance_to_current_target = troop.global_position.distance_to(potential_target.global_position)
		if distance_to_current_target < distance:
			distance = distance_to_current_target
			current_target = potential_target
	return current_target
	
func get_lowest_target():
	pass
	
func get_furthest_target():
	pass

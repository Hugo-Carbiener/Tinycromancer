class_name Troop extends CharacterBody2D

@export_group("Modules")
@export var combat_module : CombatModule
@export var movement_module : MovementModule
@export var animation_module : AnimationModule
@export var target_module : TargetModule
@export var type : TroopFactory.TROOP_TYPES
@export_group("Static values")
@export var icon : Texture2D

var faction : CombatManager.FACTIONS
var magic : RitualFactory.MAGIC
var current_state : State = IdleState.new(self, "idle")
var state_machine : StateMachine = StateMachine.new()


func setup():
	combat_module.setup()
	movement_module.setup()
	animation_module.setup()
	target_module.setup()

func is_dead() -> bool:
	return combat_module.health <= 0

func is_marked_as_dead() -> bool:
	return current_state.get_state_id() == StateMachine.STATES.DEAD

func is_target_in_range() -> bool:
	if !target_module.target: return false
	return global_position.distance_to(target_module.target.global_position) <= combat_module.attack_range

func check_state():
	var new_state_id = current_state.get_next_state()
	if new_state_id == current_state.get_state_id():
		return
	
	current_state.on_state_exit(target_module.target)
	current_state = state_machine.get_state_from_id(new_state_id, self)
	current_state.on_state_enter(target_module.target)

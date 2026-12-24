class_name CombatManager extends Node2D

enum FACTIONS {
	ALLIES,
	ENEMIES
}

static var instance : CombatManager

@export_group("Components")
@export var spawner : Spawner
@export var lich_manager : LichManager

var allies_census : Dictionary[Array, int]
var enemies_census : Dictionary[Array, int]
var ally_troops : Array[Troop]
var alive_allies : Array[Troop]
var enemy_troops : Array[Troop]
var alive_enemies : Array[Troop]

var is_fight_started : bool = false
var shot_id : int = 0

func _ready() -> void:
	if instance == null:
		instance = self
	build_level()

func build_level():
	#spend_rest_currency()
	allies_census = UserData.troops
	enemies_census = get_enemy_troops()
	ally_troops = spawner.spawn_troops_from_faction(FACTIONS.ALLIES)
	enemy_troops = spawner.spawn_troops_from_faction(FACTIONS.ENEMIES)
	alive_allies = ally_troops.duplicate()
	alive_enemies = enemy_troops.duplicate()
 
func spend_rest_currency():
	var soul_amount = UserData.resources[ResourceManager.Resources.BASIC_SOUL]
	if soul_amount <= 0: return

	var base_troop_key = [TroopFactory.TROOPS.BASE_TROOP, RitualFactory.MAGICS.BLOOD]
	if not UserData.troops.has(base_troop_key):
		UserData.troops[base_troop_key] = soul_amount
	else:
		UserData.troops[base_troop_key] += soul_amount
	SignalBus.resource_amount_updated.emit(ResourceManager.Resources.BASIC_SOUL, soul_amount, 0)
	UserData.resources.set(ResourceManager.Resources.BASIC_SOUL, 0)

func get_enemy_troops() -> Dictionary[Array, int]:
	#TODO : améliorer avec les nouvelles troop
	return {[TroopFactory.TROOPS.ENEMY_BASE_TROOP, RitualFactory.MAGICS.BLOOD] : UserData.level_number * 10}

func get_ally_troops() -> Dictionary[Array, int]:
	return allies_census

func get_alive_opponents(faction : FACTIONS) -> Array[Troop]:
	return alive_enemies if faction == FACTIONS.ALLIES else alive_allies

func get_alive_troop_from_faction(faction : FACTIONS) -> Array[Troop]:
	return alive_allies if faction == FACTIONS.ALLIES else alive_enemies

func on_troop_death(troop : Troop):
	match (troop.faction):
		FACTIONS.ALLIES: alive_allies.erase(troop)
		FACTIONS.ENEMIES: alive_enemies.erase(troop)

func start_fight():
	if !is_fight_started:
		is_fight_started = true
		SignalBus.on_battle_started.emit()
	
func _input(event: InputEvent) -> void:
	if event.is_action_released("espace"):
		start_fight()

func _physics_process(delta: float) -> void:
	if !is_fight_started: return
	# we make sure all actions are executed before recomputing the targets and states
	execute_troop_actions(delta)
	check_troop_targets()
	check_troop_states()
	check_win_condition()

## execute the action of each troop by alternating between teams
func execute_troop_actions(delta: float):
	var max_troop_amount = max(ally_troops.size(), enemy_troops.size())
	for i in range(max_troop_amount):
		if ally_troops.size() > i:
			var current_troop = ally_troops[i]
			
			current_troop.current_state.process(delta,current_troop.target_module.target)
		if enemy_troops.size() > i:
			var current_troop = enemy_troops[i]

			current_troop.current_state.process(delta,current_troop.target_module.target)

func check_troop_targets():
	var max_troop_amount = max(ally_troops.size(), enemy_troops.size())
	for i in range(max_troop_amount):
		if ally_troops.size() > i:
			if !ally_troops[i].is_marked_as_dead():
				ally_troops[i].target_module.check_target()
		if enemy_troops.size() > i:
			if !enemy_troops[i].is_marked_as_dead():
				enemy_troops[i].target_module.check_target()

func check_troop_states():
	var max_troop_amount = max(ally_troops.size(), enemy_troops.size())
	for i in range(max_troop_amount):
		if ally_troops.size() > i:
			if !ally_troops[i].is_marked_as_dead(): 
				ally_troops[i].check_state()
		if enemy_troops.size() > i:
			if !enemy_troops[i].is_marked_as_dead():
				enemy_troops[i].check_state()

func check_win_condition():
	var enemies_alive = get_alive_opponents(FACTIONS.ALLIES)
	var allies_alive = get_alive_opponents(FACTIONS.ENEMIES)
	
	
	if enemies_alive.is_empty() && is_back_to_base(allies_alive):
		win_fight()
		is_fight_started = false
	
	if allies_alive.is_empty() && is_back_to_base(enemies_alive):
		loose_fight()
		is_fight_started = false

func is_back_to_base(alive_troops : Array[Troop]):
	for i in range(alive_troops.size()):
		if alive_troops[i].current_state.get_state_id() != StateMachine.STATES.IDLE:
			return false
	return true

func win_fight():
	var soul_amount = UserData.resources[ResourceManager.Resources.BASIC_SOUL]
	var new_soul_amount = UserData.resources[ResourceManager.Resources.BASIC_SOUL] + enemy_troops.size()
	SignalBus.resource_amount_updated.emit(ResourceManager.Resources.BASIC_SOUL,  soul_amount, new_soul_amount)
	UserData.resources.set(ResourceManager.Resources.BASIC_SOUL, new_soul_amount)
	await lich_manager.on_fight_win()
	SignalBus.on_win.emit()
	UserData.level_number +=1
	take_death_into_account()
	
func take_death_into_account():
	var alive_troops_map : Dictionary[Array, int] = {}
	for alive_troop in get_alive_opponents(FACTIONS.ENEMIES):
		var troop_key = [alive_troop.type, alive_troop.magic]
		alive_troops_map.set(troop_key, alive_troops_map.get_or_add(troop_key, 0) + 1)
	UserData.troops = alive_troops_map
	
func loose_fight():
	await lich_manager.on_fight_lost()
	SignalBus.on_loss.emit()
	get_tree().quit()

class_name CombatManager extends Node2D

enum FACTIONS {
	ALLIES,
	ENEMIES
}

static var instance : CombatManager

@export_group("Components")
@export var spawner : Spawner
@export var lich_manager : LichManager

var allies : Array[Troop]
var alive_allies : Array[Troop]
var enemies : Array[Troop]
var alive_enemies : Array[Troop]
var is_fight_started : bool = false
var shot_id : int = 0

func _ready() -> void:
	if instance == null:
		instance = self
	build_level()

func build_level():
	spend_rest_currency()
	spawner.ally_troops = UserData.troops
	spawner.enemy_troops = set_enemy_troops()
	spawner.spawn_troops()
	
func spend_rest_currency():
	var soul_amount = UserData.resources[ResourceManager.Resources.BASIC_SOUL]
	if soul_amount <= 0: return

	var base_troop_key = [TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.DEFAULT]
	if not UserData.troops.has(base_troop_key):
		UserData.troops[base_troop_key] = soul_amount
	else:
		UserData.troops[base_troop_key] += soul_amount
	SignalBus.resource_amount_updated.emit(ResourceManager.Resources.BASIC_SOUL, soul_amount, 0)
	UserData.resources.set(ResourceManager.Resources.BASIC_SOUL, 0)

func set_enemy_troops() -> Dictionary[Array, int]:
	#TODO : améliorer avec les nouvelles troop
	return {[TroopFactory.TROOP_TYPES.ENEMY_BASE_TROOP, RitualFactory.MAGIC.DEFAULT] : UserData.level_number * 10}

func register_troop(troop : Troop):
	match (troop.faction):
		FACTIONS.ALLIES: 
			allies.append(troop)
			alive_allies.append(troop)
		FACTIONS.ENEMIES: 
			enemies.append(troop)
			alive_enemies.append(troop)

func get_opponents(faction : FACTIONS) -> Array[Troop]:
	return enemies if faction == FACTIONS.ALLIES else allies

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
	var max_troop_amount = max(allies.size(), enemies.size())
	for i in range(max_troop_amount):
		if allies.size() > i:
			var current_troop = allies[i]
			
			current_troop.current_state.process(delta,current_troop.target_module.target)
		if enemies.size() > i:
			var current_troop = enemies[i]

			current_troop.current_state.process(delta,current_troop.target_module.target)

func check_troop_targets():
	var max_troop_amount = max(allies.size(), enemies.size())
	for i in range(max_troop_amount):
		if allies.size() > i:
			if !allies[i].is_marked_as_dead():
				allies[i].target_module.check_target()
		if enemies.size() > i:
			if !enemies[i].is_marked_as_dead():
				enemies[i].target_module.check_target()

func check_troop_states():
	var max_troop_amount = max(allies.size(), enemies.size())
	for i in range(max_troop_amount):
		if allies.size() > i:
			if !allies[i].is_marked_as_dead(): 
				allies[i].check_state()
		if enemies.size() > i:
			if !enemies[i].is_marked_as_dead():
				enemies[i].check_state()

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
	var new_soul_amount = UserData.resources[ResourceManager.Resources.BASIC_SOUL] + enemies.size()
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

func get_opponents_in_state(faction : FACTIONS, state: StateMachine.STATES) -> Array[Troop]:
	var opps = enemies if faction == FACTIONS.ALLIES else allies
	return opps.filter(func(troop): return troop.current_state.get_state_id() == state)

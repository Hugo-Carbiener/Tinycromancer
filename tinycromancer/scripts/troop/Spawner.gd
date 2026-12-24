class_name Spawner extends Node2D
 
@export_group("Components")
@export var allies_spawn : Node2D
@export var enemies_spawn : Node2D

var furthest_troop : Troop
var vertical_offset_spawn_position : float
var step : int = 11
var max_troop_by_row : int = 20
var current_troop_by_row

func reset_vertical_offset_spawn_position(number_troops_of_type : int):
	if number_troops_of_type%2 == 0:
		vertical_offset_spawn_position = -1 * step/2.
	else:
		vertical_offset_spawn_position = 0

func update_vertical_offset_spawn_position():
	if vertical_offset_spawn_position >= 0:
		vertical_offset_spawn_position += step
	vertical_offset_spawn_position *= -1

func determine_spawn_troop_position(troop : Troop, number_troops_of_type : int):
	if furthest_troop == null:
		furthest_troop = troop
		reset_vertical_offset_spawn_position(number_troops_of_type)
		
		troop.global_position = Vector2(furthest_troop.global_position.x,(troop.global_position.y + vertical_offset_spawn_position))
		update_vertical_offset_spawn_position()
	else:
	
		if troop.movement_module.cowardice != furthest_troop.movement_module.cowardice || current_troop_by_row >= max_troop_by_row:
			reset_vertical_offset_spawn_position(number_troops_of_type)
			troop.global_position = Vector2((furthest_troop.global_position.x - step),(troop.global_position.y + vertical_offset_spawn_position))
			furthest_troop = troop
			update_vertical_offset_spawn_position()
			current_troop_by_row = 0
		
		else :
			troop.global_position = Vector2(furthest_troop.global_position.x,(troop.global_position.y + vertical_offset_spawn_position))
			update_vertical_offset_spawn_position()

func spawn_troops_from_faction(faction : CombatManager.FACTIONS) -> Array[Troop]:
	var troops : Array[Troop] = []
	var spawn = null
	furthest_troop = null
	current_troop_by_row = 0
	
	var troop_census = CombatManager.instance.allies_census if faction == CombatManager.FACTIONS.ALLIES else CombatManager.instance.enemies_census
	spawn = allies_spawn if faction == CombatManager.FACTIONS.ALLIES else enemies_spawn
	
	for troop_key in troop_census.keys():
		var troop_amount = troop_census[troop_key] 
		for i in range(troop_amount):
			var troop = TroopFactory.create_troop(troop_key[0], faction, troop_key[1])
			spawn.add_child(troop)
			determine_spawn_troop_position(troop, troop_amount)
			troop.setup()
			troops.append(troop)
			current_troop_by_row += 1
	return troops

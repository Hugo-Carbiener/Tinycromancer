class_name RitualRecipe

var troop_type : TroopFactory.TROOPS
var magic_type : RitualFactory.MAGICS
var resource_cost : Dictionary[ResourceManager.Resources, int]
var uses_left : int
var max_uses : int

func _init(_troop_type : TroopFactory.TROOPS, _magic_type : RitualFactory.MAGICS, _resource_cost : Dictionary[ResourceManager.Resources, int], uses : int):
	troop_type = _troop_type
	magic_type = _magic_type
	resource_cost = _resource_cost
	max_uses = uses
	uses_left = uses

func has_unlimited_uses() -> bool:
	return max_uses <= 0

func can_be_started() -> bool:
	for resource in resource_cost:
		if !UserData.resources.has(resource) || UserData.resources[resource] < resource_cost[resource]: return false
	return true

# returns whether the ritual recipe was consumed
func execute() -> bool:
	if not can_be_started(): return false
	
	for resource in resource_cost.keys():
		UserData.update_resources(resource, -1 * resource_cost[resource])
		
	var troop = TroopFactory.create_troop(troop_type, CombatManager.FACTIONS.ALLIES, magic_type)
	UserData.add_troop(troop)
	
	if !has_unlimited_uses():
		uses_left -= 1
		if uses_left <= 0:
			UserData.ritual_recipes.erase(self)
			SignalBus.ritual_consumed.emit()
			return true
	
	return false

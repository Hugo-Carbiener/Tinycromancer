extends Node

var resources : Dictionary[ResourceManager.Resources, int]
var level_number : int = 1
var troops : Dictionary[Array, int] = {
	[TroopFactory.TROOPS.BASE_TROOP, RitualFactory.MAGICS.DARK] : 4,
	[TroopFactory.TROOPS.BASE_TROOP, RitualFactory.MAGICS.BLOOD] : 6,
	[TroopFactory.TROOPS.BASE_TROOP, RitualFactory.MAGICS.UNHOLY] : 10,
	[TroopFactory.TROOPS.GUNNER, RitualFactory.MAGICS.DARK] : 3,
	[TroopFactory.TROOPS.GUNNER, RitualFactory.MAGICS.UNHOLY] : 2,
}
var ritual_recipes : Array[RitualRecipe]

var ritual_recipes_on_sale : Dictionary[RitualRecipe, int]

func _ready() -> void:
	init_resources()
	for i in range(15):
		var ritual = RitualFactory.get_random_ritual()
		ritual_recipes.append(ritual)

func init_resources():
	for resource in ResourceManager.Resources.values():
		resources.set(resource, 1000)

func update_resources(resource : ResourceManager.Resources, amount : int):
	var new_resource_amount = resources[resource] + amount
	SignalBus.resource_amount_updated.emit(resource, resources[resource], new_resource_amount)
	resources[resource] += amount

func get_troop_amount(troop_type : TroopFactory.TROOPS, magic : RitualFactory.MAGICS) -> int:
	var key = [troop_type, magic]
	return troops[key] if troops.has(key) else 0

func get_troops_without_magic() -> Dictionary[TroopFactory.TROOPS, int]:
	var res : Dictionary[TroopFactory.TROOPS, int]
	for key in troops.keys():
		res.set(key[0], res.get_or_add(key[0], 0) + troops[key])
	return res

func add_troop(troop : Troop):
	troops.set([troop.type, troop.magic], troops.get_or_add([troop.type, troop.magic], 0) + 1)
	SignalBus.troop_gained.emit()

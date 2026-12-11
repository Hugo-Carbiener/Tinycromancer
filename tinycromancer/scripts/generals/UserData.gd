extends Node

var resources : Dictionary[ResourceManager.Resources, int]
var level_number : int = 1
var troops : Dictionary[Array, int] = {
	[TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.BLOOD] : 50,
	[TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.DARK] : 40,
	[TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.BLOOD] : 10,
	[TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.UNHOLY] : 60,
	[TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.DARK] : 3,
	[TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.UNHOLY] : 2,
}
var ritual_recipes : Array[RitualRecipe] = [
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.DARK, {ResourceManager.Resources.BASIC_SOUL: 10}, 0),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.BLOOD, {ResourceManager.Resources.BASIC_SOUL: 10}, 2),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.DARK, {ResourceManager.Resources.BASIC_SOUL: 10}, 3),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.UNHOLY, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.BLOOD, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.UNHOLY, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.DARK, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.UNHOLY, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.BLOOD, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.DARK, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.BASE_TROOP, RitualFactory.MAGIC.UNHOLY, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.BLOOD, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.DARK, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
	RitualRecipe.create_ritual(TroopFactory.TROOP_TYPES.GUNNER, RitualFactory.MAGIC.UNHOLY, {ResourceManager.Resources.BASIC_SOUL: 10}, 1),
]

func _ready() -> void:
	init_resources()

func init_resources():
	for resource in ResourceManager.Resources.values():
		resources.set(resource, 0)

func get_troop_amount(troop_type : TroopFactory.TROOP_TYPES, magic : RitualFactory.MAGIC) -> int:
	var key = [troop_type, magic]
	return troops[key] if troops.has(key) else 0

func get_troops_without_magic() -> Dictionary[TroopFactory.TROOP_TYPES, int]:
	var res : Dictionary[TroopFactory.TROOP_TYPES, int]
	for key in troops.keys():
		res.set(key[0], res.get_or_add(key[0], 0) + troops[key])
	return res

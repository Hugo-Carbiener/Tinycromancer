extends Node2D

enum MAGICS {
	BLOOD,
	DARK,
	UNHOLY,
}

var magicNames : Dictionary[MAGICS, String] = {
	MAGICS.BLOOD : "Blood magic",
	MAGICS.DARK : "Dark magic",
	MAGICS.UNHOLY : "Unholy magic",
}

var scrollPerMagic : Dictionary[MAGICS, Texture2D] = {
	MAGICS.BLOOD : preload("res://sprites/UI_blood-magic-scroll.png"),
	MAGICS.DARK : preload("res://sprites/UI_dark-magic-scroll.png"),
	MAGICS.UNHOLY : preload("res://sprites/UI_unholy-magic-scroll.png"),
}

var icons : Dictionary[MAGICS, Texture2D] = {
	MAGICS.BLOOD : preload("res://sprites/UI_blood-magic-icon.png"),
	MAGICS.DARK : preload("res://sprites/UI_dark-magic-icon.png"),
	MAGICS.UNHOLY : preload("res://sprites/UI_unholy-magic-icon.png"),
}

var small_icons : Dictionary[MAGICS, Texture2D] = {
	MAGICS.BLOOD : preload("res://sprites/UI_blood-magic-icon-small.png"),
	MAGICS.DARK : preload("res://sprites/UI_dark-magic-icon-small.png"),
	MAGICS.UNHOLY : preload("res://sprites/UI_unholy-magic-icon-small.png"),
}

func get_random_magic_type() -> MAGICS:
	return MAGICS.values()[randi() % MAGICS.values().size()]

func get_random_ritual() -> RitualRecipe:
	return RitualRecipe.new(TroopFactory.get_random_troop_type(), get_random_magic_type(), {ResourceManager.Resources.BASIC_SOUL: randi() % (Constants.RITUAL_MAX_COST - Constants.RITUAL_MIN_COST) + Constants.RITUAL_MIN_COST}, randi() % Constants.RITUAL_MAX_USES)

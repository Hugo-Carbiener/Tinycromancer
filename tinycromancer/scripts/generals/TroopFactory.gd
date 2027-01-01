extends Node2D

var base_troop_scene : PackedScene = preload("res://scenes/actors/fighter.tscn")
var gunner_troop_scene : PackedScene = preload("res://scenes/actors/gunner.tscn")
var enemy_base_troop_scene : PackedScene = preload("res://scenes/actors/troop_enemy.tscn")

var base_troop_icon : Texture2D = preload("res://sprites/UI_troop-base-icon.png")
var gunner_icon : Texture2D = preload("res://sprites/UI_troop-gunner-icon.png")
var enemy_base_troop_icon : Texture2D = preload("res://sprites/UI_enemy-troop-base-icon.png")

enum TROOPS {
	BASE_TROOP,
	GUNNER,
	ENEMY_BASE_TROOP,
	}

var troop_icons : Dictionary[TROOPS, Texture2D] = {
	TROOPS.BASE_TROOP : base_troop_icon,
	TROOPS.GUNNER : gunner_icon,
	TROOPS.ENEMY_BASE_TROOP : enemy_base_troop_icon
}

var troop_scenes_by_id : Dictionary[TROOPS, PackedScene] = {
	TROOPS.BASE_TROOP: base_troop_scene,
	TROOPS.GUNNER: gunner_troop_scene,
	TROOPS.ENEMY_BASE_TROOP : enemy_base_troop_scene,
}

var troop_soul_values : Dictionary[TROOPS, int] = {
	TROOPS.BASE_TROOP: 1,
	TROOPS.GUNNER: 5,
	TROOPS.ENEMY_BASE_TROOP : 1,
}

func get_random_troop_type() -> TROOPS:
	return TROOPS.values()[randi() % TROOPS.values().size()]

func create_troop(troop_id : TROOPS, faction : CombatManager.FACTIONS, _magic : RitualFactory.MAGICS = RitualFactory.MAGICS.BLOOD) -> Troop:
	var troop : Troop = troop_scenes_by_id[troop_id].instantiate()
	troop.faction = faction
	troop.magic = _magic
	return troop

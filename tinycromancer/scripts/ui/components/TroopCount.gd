class_name TroopCount extends Control

const troop_count_scene : PackedScene = preload("res://scenes/ui-components/troop_count.tscn")

@export_group("Components")
@export var icon : TextureRect
@export var amount : Label

static func create_troop_count(troop_type : TroopFactory.TROOP_TYPES, troop_amount : int) -> TroopCount:
	var troop_count = troop_count_scene.instantiate()
	troop_count.setup(troop_type, troop_amount)
	return troop_count

func setup(troop_type : TroopFactory.TROOP_TYPES, troop_amount : int):
	icon.texture = TroopFactory.troop_icons[troop_type]
	amount.text = "x" + str(troop_amount)

class_name SacrificeQueueElement extends Control

const queue_element_scene : PackedScene = preload("res://scenes/workshops/shop/sacrifice_queue_element.tscn")

@export_group("Components")
@export var troop_icon : TextureRect
@export var magic_icon : TextureRect
@export var troop_amount : Label

var amount : int

static func create_sacrifice_queue_element(troop : TroopFactory.TROOPS, magic : RitualFactory.MAGICS) -> SacrificeQueueElement:
	var element = queue_element_scene.instantiate()
	element.setup(troop, magic)
	return element

func setup(troop : TroopFactory.TROOPS, magic : RitualFactory.MAGICS):
	troop_icon.texture = TroopFactory.troop_icons[troop]
	magic_icon.texture = RitualFactory.small_icons[magic]
	update_amount(1)

func update_amount(amount_update : int):
	amount += amount_update
	troop_amount.text = "x" + str(amount)

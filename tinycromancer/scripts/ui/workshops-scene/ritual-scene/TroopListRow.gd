class_name TroopListRow extends Control

const troop_list_row_scene : PackedScene = preload("res://scenes/workshops/ritual/troop_list_row.tscn")

@export_group("Components")
@export var troop_count_container : Control
@export var opened_indicator : TextureRect
@export var closed_indicator : TextureRect
@export var button : TextureButton

var is_opened = false

static func create_troop_list_row(troop_type : TroopFactory.TROOP_TYPES, troop_amount_blood : int, troop_amount_dark : int, troop_amount_unholy : int) -> TroopListRow:
	var list_row = troop_list_row_scene.instantiate()
	list_row.setup(troop_type, troop_amount_blood, troop_amount_dark, troop_amount_unholy)
	return list_row

func setup(troop_type : TroopFactory.TROOP_TYPES, troop_amount_blood : int, troop_amount_dark : int, troop_amount_unholy : int):
	opened_indicator.visible = false
	closed_indicator.visible = true
	button.pressed.connect(toggle)
	var troop_count = TroopCount.create_troop_count(troop_type, troop_amount_blood + troop_amount_dark + troop_amount_unholy)
	troop_count_container.add_child(troop_count)

func toggle():
	opened_indicator.visible = is_opened
	closed_indicator.visible = !is_opened
	is_opened = !is_opened

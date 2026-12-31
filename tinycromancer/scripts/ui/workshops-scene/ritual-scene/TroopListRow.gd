class_name TroopListRow extends Control

const troop_list_row_scene : PackedScene = preload("res://scenes/workshops/ritual/troop_list_row.tscn")

@export_group("Components")
@export var troop_count_container : Control
@export var troop_icon : TextureRect
@export var troop_amount : Label
@export var highlight_texture : NinePatchRect
@export var opened_indicator : TextureRect
@export var closed_indicator : TextureRect
@export var button : TextureButton
@export var collasped_area_container : Control
@export var blood_count_label : Label
@export var dark_count_label : Label
@export var unholy_count_label : Label
@export var quantity_buttons : Array[QuantityButton]

var troop_type : TroopFactory.TROOPS

var is_opened = false
var opened_minimum_size : Vector2

static func create_troop_list_row(_troop_type : TroopFactory.TROOPS, troop_amount_blood : int, troop_amount_dark : int, troop_amount_unholy : int) -> TroopListRow:
	var list_row = troop_list_row_scene.instantiate()
	list_row.setup(_troop_type, troop_amount_blood, troop_amount_dark, troop_amount_unholy)
	return list_row

func setup(_troop_type : TroopFactory.TROOPS, troop_amount_blood : int, troop_amount_dark : int, troop_amount_unholy : int):
	troop_type = _troop_type
	opened_indicator.visible = false
	closed_indicator.visible = true
	button.pressed.connect(toggle)
	mouse_entered.connect(on_mouse_enter)
	mouse_exited.connect(on_mouse_exit)
	troop_icon.texture = TroopFactory.troop_icons[troop_type]
	troop_amount.text = "x" + str(troop_amount_blood + troop_amount_dark + troop_amount_unholy)
	# setup collasped area
	blood_count_label.text = "x" + str(troop_amount_blood)
	dark_count_label.text = "x" + str(troop_amount_dark)
	unholy_count_label.text = "x" + str(troop_amount_unholy)
	opened_minimum_size = collasped_area_container.get_combined_minimum_size()
	collasped_area_container.custom_minimum_size = collasped_area_container.get_combined_minimum_size()
	collasped_area_container.custom_minimum_size.y = 0.

func with_quantity_buttons() -> TroopListRow:
	for qty_button in quantity_buttons:
		qty_button.visible = true
		qty_button.troop_type = troop_type
	return self

func toggle():
	is_opened = !is_opened
	opened_indicator.visible = is_opened
	closed_indicator.visible = !is_opened
	toggle_collapsed_area()

func toggle_collapsed_area():
	var from = opened_minimum_size.y if !is_opened else 0.
	var to = opened_minimum_size.y if is_opened else 0.
	var tween = get_tree().create_tween()
	tween.tween_property(collasped_area_container, "custom_minimum_size:y", to, Constants.SHORT_TRANSITION_DURATION).from(from).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

func on_mouse_enter():
	highlight_texture.visible = true
	
func on_mouse_exit():
	highlight_texture.visible = false
	

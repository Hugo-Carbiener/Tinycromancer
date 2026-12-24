class_name ResourceCost extends Control

const resource_cost_scene : PackedScene = preload("res://scenes/ui-components/resource_cost.tscn")

@export var resource_amount_label : Label
@export var resource_icon : TextureRect
@export_group("Colors")
@export var missing_resource_color : Color
@export var filled_resource_color : Color
@export var default_color : Color
@export var highlight_color : Color

var resource : ResourceManager.Resources
var amount : int
var filled : bool = false

static func create_resource_cost(target_resource : ResourceManager.Resources, _amount : int, interactive : bool = true) -> ResourceCost:
	var resource_cost = resource_cost_scene.instantiate()
	resource_cost.setup_cost(target_resource, _amount)
	if interactive:
		resource_cost.setup_interactions()
	return resource_cost

func setup_cost(target_resource : ResourceManager.Resources, _amount : int):
	resource = target_resource
	amount = _amount
	resource_icon.texture = ResourceManager.resource_icons[target_resource]
	resource_amount_label.text = str(_amount)
	resource_amount_label.label_settings = resource_amount_label.label_settings.duplicate()
	resource_amount_label.label_settings.font_color = default_color

func update_status():
	SignalBus.resource_amount_updated.connect(setup_color)

func setup_interactions():
	setup_color()
	mouse_entered.connect(on_mouse_enter)
	mouse_exited.connect(on_mouse_exit)

func setup_color():
	resource_amount_label.label_settings.font_color = get_base_color()


func on_mouse_enter():
	resource_amount_label.label_settings.font_color = highlight_color

func on_mouse_exit():
	resource_amount_label.label_settings.font_color = get_base_color()

func get_base_color() -> Color:
	if UserData.resources[resource] < amount:
		return missing_resource_color
	
	if UserData.resources[resource] > amount:
		return filled_resource_color
	
	if filled:
		return filled_resource_color
	
	return default_color

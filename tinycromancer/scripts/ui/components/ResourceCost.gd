class_name ResourceCost extends Control

const resource_cost_scene : PackedScene = preload("res://scenes/ui-components/resource_cost.tscn")

@export var resource_amount_label : Label
@export var resource_icon : TextureRect
var amount : int

static func create_resource_cost(resource : ResourceManager.Resources, _amount : int) -> ResourceDisplay:
	var resource_cost = resource_cost_scene.instantiate()
	resource_cost.setup_cost(resource, _amount)
	return resource_cost

func setup_cost(target_resource : ResourceManager.Resources, _amount : int):
	amount = _amount
	resource_icon.texture = ResourceManager.resource_icons[target_resource]
	resource_amount_label.text = str(_amount)

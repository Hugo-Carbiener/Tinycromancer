class_name RitualRecipe extends Control

const ritual_scene : PackedScene = preload("res://scenes/ui-components/ritual_recipe.tscn")

@export_group("Components")
@export var background_texture : TextureRect
@export var outline_texture : TextureRect
@export var troop_texture : TextureRect
@export var tooltip : TooltipFactory
@export var button : TextureButton

var troop_type : TroopFactory.TROOP_TYPES
var magic_type : RitualFactory.MAGIC
var resource_cost : Dictionary[ResourceManager.Resources, int]
var uses_left : int
var max_uses : int

static func create_ritual(_troop_type : TroopFactory.TROOP_TYPES, _magic_type : RitualFactory.MAGIC, _resource_cost : Dictionary[ResourceManager.Resources, int], uses : int) -> RitualRecipe:
	var ritual = ritual_scene.instantiate()
	ritual.setup(_troop_type, _magic_type, _resource_cost, uses)
	return ritual

func setup(_troop_type : TroopFactory.TROOP_TYPES, _magic_type : RitualFactory.MAGIC, _resource_cost : Dictionary[ResourceManager.Resources, int], uses : int):
	pivot_offset = size / 2.
	troop_type = _troop_type
	magic_type = _magic_type
	resource_cost = _resource_cost
	max_uses = uses
	uses_left = uses
	init_signals()
	init_sprites()
	init_tooltip()

func init_signals():
	mouse_entered.connect(on_mouse_enter)
	mouse_exited.connect(on_mouse_exit)
	button.pressed.connect(on_click)

func init_sprites():
	background_texture.texture = RitualFactory.scrollPerMagic[magic_type]
	troop_texture.texture = TroopFactory.troop_icons[troop_type]

func init_tooltip():
	tooltip.preloaded_tooltip = RitualTooltip.create_ritual_tooltip(self)

func on_mouse_enter():
	AnimationsUtils.animate_scale(self, scale, scale * Constants.DEFAULT_GROW_FACTOR, Constants.SHORT_TRANSITION_DURATION)

func on_mouse_exit():
		AnimationsUtils.animate_scale(self, scale, Vector2.ONE, Constants.SHORT_TRANSITION_DURATION)

func select():
	outline_texture.visible = true

func unselect():
	outline_texture.visible = false

func on_click():
	SignalBus.ritual_recipe_clicked.emit(self)

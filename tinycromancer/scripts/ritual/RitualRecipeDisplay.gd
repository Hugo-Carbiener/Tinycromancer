class_name RitualRecipeDisplay extends Control

const ritual_scene : PackedScene = preload("res://scenes/ui-components/ritual_recipe_display.tscn")

@export_group("Components")
@export var background_texture : TextureRect
@export var outline_texture : TextureRect
@export var troop_texture : TextureRect
@export var tooltip : TooltipFactory
@export var button : TextureButton

var ritual_recipe : RitualRecipe

static func create_ritual_display(_ritual_recipe : RitualRecipe) -> RitualRecipeDisplay:
	var ritual = ritual_scene.instantiate()
	ritual.setup(_ritual_recipe)
	return ritual

func setup(_ritual_recipe : RitualRecipe):
	pivot_offset = size / 2.
	ritual_recipe = _ritual_recipe
	init_signals()
	init_sprites()
	unselect()

func with_tooltip() -> RitualRecipeDisplay:
	init_tooltip()
	return self

func init_signals():
	mouse_entered.connect(on_mouse_enter)
	mouse_exited.connect(on_mouse_exit)
	button.pressed.connect(on_click)

func init_sprites():
	background_texture.texture = RitualFactory.scrollPerMagic[ritual_recipe.magic_type]
	troop_texture.texture = TroopFactory.troop_icons[ritual_recipe.troop_type]

func init_tooltip():
	tooltip.preloaded_tooltip = RitualTooltip.create_ritual_tooltip(ritual_recipe)
	tooltip.tooltip_text = "."

func on_mouse_enter():
	AnimationsUtils.animate_scale(self, scale, scale * Constants.DEFAULT_GROW_FACTOR, Constants.SHORT_TRANSITION_DURATION)

func on_mouse_exit():
		AnimationsUtils.animate_scale(self, scale, Vector2.ONE, Constants.SHORT_TRANSITION_DURATION)

func select():
	outline_texture.modulate.a = 1

func unselect():
	outline_texture.modulate.a = 0

func on_click():
	SignalBus.ritual_recipe_clicked.emit(self)

func execute():
	var ritual_consumed = ritual_recipe.execute()
	if ritual_consumed:
		queue_free()

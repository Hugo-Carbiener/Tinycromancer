class_name RitualUI extends Control

const RITUAL_PER_PAGE = 3

@export_group("Troop count components")
@export var troop_table : Control
@export_group("Ritual recipes components")
@export var ritual_recipe_container : HBoxContainer
@export var page_indicator_container : HBoxContainer
@export var previous_page_button : TextureButton
@export var next_page_button : TextureButton
@export_group("Select recipe area components")
@export var recipe_selected_area : MarginContainer
@export var no_recipe_selected_area : MarginContainer
@export var scroll_icon : TextureRect
@export var troop_icon : TextureRect
@export var troop_detail_troop_icon : TextureRect
@export var troop_detail_magic_icon : TextureRect
@export var troop_detail_uses : Label 
@export var troop_detail_uses_container : Control 
@export var troop_detail_costs_container : GridContainer 
@export var start_ritual_button : TextureButton

#@export var troop_detail_uses : Label

var selected_ritual_recipe : RitualRecipe
var page_indicators : Array[PageIndicator]
var current_page : int
var tweens : Array[Tween]

func _ready() -> void:
	current_page = 1
	init_troop_summary()
	init_ritual_recipes_selection_area(current_page)
	init_selected_ritual_recipe()
	init_buttons()
	init_signal()

func init_troop_summary():
	for troop_rows in troop_table.get_children():
		troop_rows.queue_free()
	for troop_type in TroopFactory.TROOPS.values():
		var blood_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.BLOOD)
		var dark_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.DARK)
		var unholy_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.UNHOLY)
		if blood_troop_amount + dark_troop_amount + unholy_troop_amount == 0: continue
		
		var row = TroopListRow.create_troop_list_row(troop_type, blood_troop_amount, dark_troop_amount, unholy_troop_amount)
		troop_table.add_child(row)

func init_ritual_recipes_selection_area(page :  int):
	init_page_indicators()
	init_ritual_recipes(page)

func init_page_indicators():
	for page_indicator in page_indicators:
		page_indicator.queue_free()
	page_indicators.clear()
	for i in range(get_page_amount()):
		var page_indicator = PageIndicator.create_page_indicator()
		page_indicators.append(page_indicator)
		page_indicator_container.add_child(page_indicator)
	page_indicators[0].select_page()

func init_ritual_recipes(page :  int):
	reset_ritual_recipes()
	var ritual_recipe_amount = RITUAL_PER_PAGE if page != get_page_amount() else UserData.ritual_recipes.size() % RITUAL_PER_PAGE
	for i in range((page - 1) * RITUAL_PER_PAGE, (page - 1) * RITUAL_PER_PAGE + ritual_recipe_amount, 1):
		var ritual_recipe = UserData.ritual_recipes[i]
		ritual_recipe_container.add_child(ritual_recipe)

func init_selected_ritual_recipe():
	no_recipe_selected_area.visible = true
	recipe_selected_area.visible = false

func init_buttons():
	previous_page_button.pressed.connect(display_previous_page)
	next_page_button.pressed.connect(display_next_page)
	start_ritual_button.pressed.connect(on_ritual_started)
	update_button_status()

func init_signal():
	SignalBus.ritual_recipe_clicked.connect(on_ritual_recipe_clicked)
	SignalBus.troop_gained.connect(init_troop_summary)
	SignalBus.ritual_consumed.connect(on_ritual_consumed)

func update_button_status():
	previous_page_button.disabled = current_page <= 1
	next_page_button.disabled = current_page >= get_page_amount()

func get_page_amount() -> int:
	return ceil(UserData.ritual_recipes.size() / float(RITUAL_PER_PAGE))

func display_previous_page():
	update_button_status()
	if current_page <= 1: return
	
	var new_page = current_page - 1
	reset_ritual_recipes()
	init_ritual_recipes(new_page)
	page_indicators[current_page - 1].unselect_page()
	page_indicators[new_page - 1].select_page()
	current_page = new_page
	update_button_status()

func display_next_page():
	update_button_status()
	if current_page >= get_page_amount(): return
	
	var new_page = current_page + 1
	reset_ritual_recipes()
	init_ritual_recipes(new_page)
	page_indicators[current_page - 1].unselect_page()
	page_indicators[new_page - 1].select_page()
	current_page = new_page
	update_button_status()

func reset_ritual_recipes():
	for ritual_recipe in ritual_recipe_container.get_children():
		ritual_recipe_container.remove_child(ritual_recipe)

func on_ritual_recipe_clicked(recipe : RitualRecipe):
	if selected_ritual_recipe == null:
		select_ritual_recipe(recipe)
	else:
		if selected_ritual_recipe == recipe:
			unselect_ritual_recipe()
		else:
			unselect_ritual_recipe()
			select_ritual_recipe(recipe)

func select_ritual_recipe(recipe : RitualRecipe):
	no_recipe_selected_area.visible = false
	recipe_selected_area.visible = true
	start_ritual_button.disabled = false
	selected_ritual_recipe = recipe
	selected_ritual_recipe.select()
	dispatch_selected_recipe(recipe)

func dispatch_selected_recipe(recipe : RitualRecipe):
	scroll_icon.texture = RitualFactory.scrollPerMagic[recipe.magic_type]
	troop_icon.texture = TroopFactory.troop_icons[recipe.troop_type]
	troop_detail_troop_icon.texture = TroopFactory.troop_icons[recipe.troop_type]
	troop_detail_magic_icon.texture = RitualFactory.icons[recipe.magic_type]
	troop_detail_uses.text = str(recipe.uses_left) + "/" + str(recipe.max_uses) if recipe.max_uses > 0 else "∞"
	for cost_indicator in troop_detail_costs_container.get_children():
		cost_indicator.queue_free()
	for cost_resource in recipe.resource_cost:
		var cost_indicator = ResourceCost.create_resource_cost(cost_resource, recipe.resource_cost[cost_resource])
		troop_detail_costs_container.add_child(cost_indicator)
	
	troop_detail_troop_icon.modulate.a = 0
	troop_detail_magic_icon.modulate.a = 0
	troop_detail_uses_container.modulate.a = 0
	
	await AnimationsUtils.fade(troop_detail_troop_icon, 1., 0.2)
	await AnimationsUtils.fade(troop_detail_magic_icon, 1., 0.2)
	await AnimationsUtils.fade(troop_detail_uses_container, 1., 0.2)

func unselect_ritual_recipe():
	no_recipe_selected_area.visible = true
	recipe_selected_area.visible = false
	start_ritual_button.disabled = true
	selected_ritual_recipe.unselect()
	selected_ritual_recipe = null

func on_ritual_started():
	if selected_ritual_recipe == null: return
	
	var executed = selected_ritual_recipe.execute()
	if selected_ritual_recipe == null: return
	
	if executed:
		troop_detail_uses.text = str(selected_ritual_recipe.uses_left) + "/" + str(selected_ritual_recipe.max_uses) if !selected_ritual_recipe.has_unlimited_uses() else "∞"

func on_ritual_consumed():
	init_ritual_recipes_selection_area(current_page)
	unselect_ritual_recipe()

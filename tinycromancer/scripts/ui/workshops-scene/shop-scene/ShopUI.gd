extends Control

@export_group("Scroll shop components")
@export var scroll_display_container : HBoxContainer
@export var scroll_cost_container : HBoxContainer
@export_group("Troop table components")
@export var troop_table : VBoxContainer

func _ready() -> void:
	init_troop_summary()

func generate_shop():
	# TODO move this to end of fight to avoid regenerating shop on tab change
	pass

func init_troop_summary():
	for troop_rows in troop_table.get_children():
		troop_rows.queue_free()
	for troop_type in TroopFactory.TROOPS.values():
		var blood_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.BLOOD)
		var dark_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.DARK)
		var unholy_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.UNHOLY)
		if blood_troop_amount + dark_troop_amount + unholy_troop_amount == 0: continue
		
		var row = TroopListRow.create_troop_list_row(troop_type, blood_troop_amount, dark_troop_amount, unholy_troop_amount).with_quantity_buttons()
		troop_table.add_child(row)

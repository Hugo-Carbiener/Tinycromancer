extends Control

@export_group("Scroll sale module components")
@export var scroll_display_container : HBoxContainer
@export var scroll_cost_container : HBoxContainer
@export_group("Sacrifice module components")
@export var sacrifice_transition_duration : float
@export var sacrifice_button : TextureButton
@export var queue_container : HBoxContainer
@export var selection_hint : Label
@export var sacrifice_hint : Label
@export var yield_label : Label
@export_group("Troop table components")
@export var troop_table : VBoxContainer

var troop_rows : Dictionary[TroopFactory.TROOPS, TroopListRow]
var sacrifice_queue : Dictionary[Array, SacrificeQueueElement]

var validation_in_progress = false
var validation_progress = 0.

func _ready() -> void:
	init_troop_summary()
	init_sacrifice_queue()
	update_hint_texts()
	init_signals()

func _process(delta: float) -> void:
	check_sacrifice_validation(delta)
 
func generate_shop():
	# TODO move this to end of fight to avoid regenerating shop on tab change
	pass

func init_troop_summary():
	for troop_row in troop_table.get_children():
		troop_row.queue_free()
	for troop_type in TroopFactory.TROOPS.values():
		var blood_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.BLOOD)
		var dark_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.DARK)
		var unholy_troop_amount = UserData.get_troop_amount(troop_type, RitualFactory.MAGICS.UNHOLY)
		if blood_troop_amount + dark_troop_amount + unholy_troop_amount == 0: continue
		
		var row = TroopListRow.create_troop_list_row(troop_type, blood_troop_amount, dark_troop_amount, unholy_troop_amount).with_quantity_buttons()
		troop_table.add_child(row)
		troop_rows.set(troop_type, row)

func init_sacrifice_queue():
	for queue_element in queue_container.get_children():
		queue_element.queue_free()
	update_sacrifice_yield()
	update_quantity_buttons()

func init_signals():
	SignalBus.troop_plus_clicked.connect(add_troop_to_queue)
	SignalBus.troop_minus_clicked.connect(remove_troop_from_queue)
	sacrifice_button.button_down.connect(toggle_sacrifice_validation.bind(true))
	sacrifice_button.button_up.connect(toggle_sacrifice_validation.bind(false))

func toggle_sacrifice_validation(started : bool):
	if started && sacrifice_queue.is_empty(): return
	
	validation_in_progress = started

func check_sacrifice_validation(delta : float):
	if !validation_in_progress: return
	
	validation_progress += delta / sacrifice_transition_duration
	if validation_progress >= 1:
		validation_progress = 0
		execute_sacrifice()

func execute_sacrifice():
	UserData.update_resources(ResourceManager.Resources.BASIC_SOUL, get_sacrifice_amount())
	for key in sacrifice_queue.keys():
		var sacrifice_queue_element = sacrifice_queue[key]
		UserData.troops[key] -= sacrifice_queue_element.amount
		sacrifice_queue_element.queue_free()
	sacrifice_queue.clear()
	init_troop_summary()

func add_troop_to_queue(troop : TroopFactory.TROOPS, magic : RitualFactory.MAGICS):
	var key = [troop, magic]
	if !sacrifice_queue.has(key):
		var was_empty = sacrifice_queue.is_empty()
		var queue_element = SacrificeQueueElement.create_sacrifice_queue_element(troop, magic)
		queue_container.add_child(queue_element)
		sacrifice_queue.set(key, queue_element)
		if was_empty:
			update_hint_texts()
	else:
		var sacrifice_queue_element = sacrifice_queue.get(key)
		sacrifice_queue_element.update_amount(1)
	update_sacrifice_yield()
	update_quantity_buttons()

func remove_troop_from_queue(troop : TroopFactory.TROOPS, magic : RitualFactory.MAGICS):
	var key = [troop, magic]
	if !sacrifice_queue.has(key): return
	
	var sacrifice_queue_element = sacrifice_queue.get(key)
	if sacrifice_queue_element.amount > 1:
		sacrifice_queue_element.update_amount(-1)
	else:
		sacrifice_queue.erase(key)
		sacrifice_queue_element.queue_free()
		if sacrifice_queue.is_empty():
			update_hint_texts()
	update_sacrifice_yield()
	update_quantity_buttons()

func update_hint_texts():
	AnimationsUtils.fade(sacrifice_hint, 
	1 if !sacrifice_queue.is_empty() else 0,
	Constants.DEFAULT_TRANSITION_DURATION)
	AnimationsUtils.fade(selection_hint,
	1 if sacrifice_queue.is_empty() else 0,
	Constants.DEFAULT_TRANSITION_DURATION)

func update_quantity_buttons():
	for troop_row in troop_rows.values():
		for quantity_button in troop_row.quantity_buttons:
			var key = [quantity_button.troop_type , quantity_button.magic]
			match(quantity_button.action):
				QuantityButton.ACTION.MINUS: quantity_button.disabled = !sacrifice_queue.has(key)
				QuantityButton.ACTION.PLUS: quantity_button.disabled = (sacrifice_queue.has(key) and sacrifice_queue.get(key).amount == UserData.troops.get(key)) or !UserData.troops.has(key)

func update_sacrifice_yield():
	yield_label.text = "x" + str(get_sacrifice_amount())

func get_sacrifice_amount() -> int:
	var total = 0
	for key in sacrifice_queue.keys():
		total += sacrifice_queue[key].amount * TroopFactory.troop_soul_values[key[0]]
	return total

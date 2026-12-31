class_name QuantityButton extends TextureButton

enum ACTION {
	PLUS, MINUS
}

@export var action : ACTION
@export var magic : RitualFactory.MAGICS
var troop_type : TroopFactory.TROOPS

func _ready() -> void:
	pressed.connect(on_pressed)

func on_pressed():
	if troop_type == null:
		printerr("Troop type not set on quantity button " + str(get_path()))
		return
	match (action):
		ACTION.PLUS: SignalBus.troop_plus_clicked.emit(troop_type, magic)
		ACTION.MINUS: SignalBus.troop_minus_clicked.emit(troop_type, magic)

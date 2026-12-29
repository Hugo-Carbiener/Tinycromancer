class_name Candle extends Control

@export var lit_candle : AnimatedTextureRect
@export var unlit_candle : AnimatedTextureRect
@export var light_point : PointLight2D

var lit : bool = false

func toggle(transition_duration : float):
	lit = !lit
	await AnimationsUtils.animate_float(
		func(x): 
			light_point.energy = x
			light_point.texture_scale = x,
		0. if lit else 1., 
		1. if lit else 0., 
		transition_duration
	)
	lit_candle.visible = lit
	unlit_candle.visible = !lit

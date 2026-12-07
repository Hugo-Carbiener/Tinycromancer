class_name MovementModule extends Node2D

var troop : Troop
@export var movement_speed : int
@export var navigation_agent : NavigationAgent2D
@export var collision_shape : CollisionShape2D
@export_range(0,20,1) var cowardice : int

var initial_position : Vector2

func setup():
	# Must be called after troop is set in hierarchy
	troop = get_parent()
	initial_position = global_position

func set_destination(destination : Vector2):
	navigation_agent.target_position = destination

func reset(target : Troop):
	set_destination(target.global_position)

func process(delta : float, target : Troop):
	if target != null:
		set_destination(target.global_position)
	if !navigation_agent.is_target_reached():
		var direction = (navigation_agent.get_next_path_position() - global_position).normalized()
		troop.animation_module.flip_h = direction.x < 0
		troop.velocity = direction * movement_speed * delta
		troop.move_and_slide()

class_name AnimatedTextureRect extends TextureRect

@export var frames_per_row : int
@export var frames_per_column : int
@export var frames_per_second : float

# spritesheet data
var frame_amount : int
var frame_size : Vector2i
var frame_coordinates : Dictionary[int, Vector2i]
var time_per_frame : float

# animation data
var current_frame : int
var timer : float = 0 

func _ready() -> void:
	init_texture_rect()
	slice_spritesheet()

func _process(delta: float) -> void:
	timer += delta
	if timer >= time_per_frame:
		set_frame((current_frame + 1) % frame_amount)

func init_texture_rect():
	if texture is not AtlasTexture:
		printerr("Wrong texture type used in animated texture type. Use AtlasTexture.")
		return

func slice_spritesheet():
	frame_amount = 0
	frame_size = texture.atlas.get_size() / Vector2(frames_per_row, frames_per_column)
	for y in range(frames_per_column):
		for x in range(frames_per_row):
			frame_amount += 1
			var frame_index = x + (frames_per_row * y)
			var coords = Vector2i(x, y) * frame_size
			frame_coordinates.set(frame_index, coords)
	if frame_amount != frame_coordinates.size():
		printerr("Error while slicing Animated Texture Rect spritesheet: frame amount and coordinates do not match.")
	time_per_frame = 1. / frames_per_second

func set_frame(frame_index : int):
	texture.region = get_frame_region(frame_index)
	timer = 0
	current_frame = frame_index

func get_frame_region(frame_index : int) -> Rect2:
	var coords = frame_coordinates[frame_index]
	return Rect2(coords.x, coords.y, frame_size.x, frame_size.y)

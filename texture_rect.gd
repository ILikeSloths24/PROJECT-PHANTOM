extends TextureRect

@export var movement_strength: float = 15.0

var original_position: Vector2


func _ready():
	original_position = position


func _process(_delta):
	var screen_size = get_viewport_rect().size
	var mouse_position = get_viewport().get_mouse_position()

	var direction = (mouse_position - screen_size / 2.0) / (screen_size / 2.0)

	position = original_position - direction * movement_strength

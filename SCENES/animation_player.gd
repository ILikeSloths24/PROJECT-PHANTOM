extends AnimationPlayer

@onready var animation_player: AnimationPlayer = $Animation

func _ready():
	animation_player.play("intro cutscene")

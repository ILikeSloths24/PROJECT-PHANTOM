extends AnimationPlayer

@onready var cutscene_camera: Camera3D = $"Cutscene camera"
@onready var player_camera: Camera3D = $"../You/Head/Camera3D"
@onready var player: CharacterBody3D = $"../You"
@onready var enemy: CharacterBody3D = $"../Enemy"

func _ready():
	player.set_physics_process(false)
	enemy.set_physics_process(false)
	
	cutscene_camera.make_current()
	play("intro cutscene")


	$"../CanvasLayer/Panel".start_dialogue()
	
	await animation_finished
	$"../CanvasLayer/Panel".visible = false
	await get_tree().create_timer(5.0).timeout
	
	player_camera.make_current()
	
	player.set_physics_process(true)
	enemy.set_physics_process(true)

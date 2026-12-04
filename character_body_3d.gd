extends CharacterBody3D

@export var speed: float = 4.0

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

var player: Node3D

func _ready():
	print("ENEMY IS ALIVE")

	player = get_tree().get_first_node_in_group("player")

	if player == null:
		print("ERROR: Player not found!")
	else:
		print("Player found!")

func _physics_process(delta):
	if player == null:
		return

	nav_agent.target_position = player.global_position

	print("Path found: ", not nav_agent.is_navigation_finished())
	print("Distance to target: ", nav_agent.distance_to_target())

	var next_position = nav_agent.get_next_path_position()
	print("Next position: ", next_position)

	var direction = global_position.direction_to(next_position)

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = 0

	move_and_slide()


func _on_attack_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.respawn()

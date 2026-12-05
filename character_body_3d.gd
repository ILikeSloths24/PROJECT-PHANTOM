extends CharacterBody3D
@export var vision_distance: float = 10.0
@export var speed: float = 3.0
@export var roam_speed: float = 1.5

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

var player: Node3D
var was_crouching = false
var was_roaming = false

func _ready():
	print("ENEMY IS ALIVE")

	player = get_tree().get_first_node_in_group("player")

	if player == null:
		print("ERROR: Player not found!")
	else:
		print("Player found!")


func _physics_process(_delta):
	if player == null:
		return

	var crouching = Input.is_action_pressed("Crouch")
	var spotted = can_see_player()

	if not crouching or spotted:
		was_roaming = false

		nav_agent.target_position = player.global_position
		move_towards_target(speed)

	else:
		if not was_roaming or nav_agent.is_navigation_finished():
			choose_roam_target()

		was_roaming = true
		move_towards_target(roam_speed)

func choose_roam_target():
	var map = nav_agent.get_navigation_map()

	var random_position = NavigationServer3D.map_get_random_point(
		map,
		nav_agent.navigation_layers,
		true
	)

	nav_agent.target_position = random_position


func move_towards_target(move_speed):
	var next_position = nav_agent.get_next_path_position()

	var direction = global_position.direction_to(next_position)
	direction.y = 0
	direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	if not is_on_floor():
		velocity.y -= 9.8 * get_physics_process_delta_time()
	else:
		velocity.y = 0

	move_and_slide()


func _on_attack_area_body_entered(body: Node3D):
	if body.is_in_group("player"):
		body.respawn()

func can_see_player() -> bool:
	var distance = global_position.distance_to(player.global_position)

	if distance > vision_distance:
		return false

	var space_state = get_world_3d().direct_space_state

	var from = global_position + Vector3.UP * 1.5
	var to = player.global_position + Vector3.UP * 1.0

	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]

	var result = space_state.intersect_ray(query)

	return result.get("collider") == player

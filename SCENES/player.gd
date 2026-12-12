extends CharacterBody3D

@onready var lecturn_arrow: Polygon2D = $CanvasLayer/ArrowPivot/LecturnArrow
@onready var wall_ray: RayCast3D = $Head/Camera3D/RayCast3D
@onready var hold_point: Marker3D = $Head/Camera3D/Marker3D
@onready var camera: Camera3D = $Head/Camera3D
@onready var head: Node3D = $Head
@onready var Torch_light: SpotLight3D = $Head/Torch_light
@onready var interact_prompt: Label3D = $Head/Camera3D/InteractPrompt
@export var lecturn: Node3D
@export var mouse_sensitivity: float = 0.003


const CROUCH_SPEED: float = 2
const WALK_SPEED: float = 4.5
const SPRINT_SPEED: float = 7.0
const JUMP_VELOCITY: float = 5.0
const JUMP_MULTIPLIER_ON_RELEASE: float = 0.75
const STAND_HEIGHT: float = 0.5
const CROUCH_HEIGHT: float = 0.2

var current_speed: float = 0.0
var held_object: RigidBody3D = null
var spawn_position = Vector3(-11.955, 1.763, 2.549)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	

func handle_crouch() -> void:
	if Input.is_action_pressed("Crouch"):
		head.position.y = CROUCH_HEIGHT
	else:
		head.position.y = STAND_HEIGHT


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	handle_crouch()

	if Input.is_action_just_pressed("Jump") and not Input.is_action_pressed("Crouch") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_released("Jump") and velocity.y > 0.0:
		velocity.y *= JUMP_MULTIPLIER_ON_RELEASE

	if Input.is_action_pressed("Crouch"):
		current_speed = CROUCH_SPEED
	elif Input.is_action_pressed("Sprint"):
		current_speed = SPRINT_SPEED
	else:
		current_speed = WALK_SPEED

	var input_dir := Input.get_vector("Left", "Right", "Up", "Down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if is_on_floor() and direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	elif is_on_floor():
		handle_lateral_inertia(direction, delta, 5.0)
	else:
		handle_lateral_inertia(direction, delta, 1.0)

	move_and_slide()
	update_held_object()
	update_interact_prompt()
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * GameData.mouse_sensitivity)
		head.rotate_x(-event.relative.y * GameData.mouse_sensitivity)
		print("PLAYER: ", GameData.mouse_sensitivity)
	if event.is_action_pressed("Interact"):
		if held_object == null:
			pick_up_object()
		else:
			drop_object()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Torch interact"):
		Torch_light.visible = !Torch_light.visible

	head.rotation.x = clamp(
		head.rotation.x,
		deg_to_rad(-89.0),
		deg_to_rad(89.0)
	)


func handle_lateral_inertia(direction: Vector3, delta: float, amount: float) -> void:
	velocity.x = lerp(velocity.x, direction.x * current_speed, delta * amount)
	velocity.z = lerp(velocity.z, direction.z * current_speed, delta * amount)

	
func pick_up_object() -> void:
	var space_state = get_world_3d().direct_space_state

	var query = PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position + -camera.global_transform.basis.z * 3.0
	)

	query.collision_mask = 1

	var result = space_state.intersect_ray(query)

	if result:
		var object = result.collider

		if object is RigidBody3D and object.is_in_group("pickupable"):
			held_object = object

			held_object.freeze = true
			held_object.linear_velocity = Vector3.ZERO
			held_object.angular_velocity = Vector3.ZERO

			held_object.reparent(hold_point, true)
			held_object.global_transform = hold_point.global_transform


func drop_object() -> void:
	if held_object == null:
		return

	var object = held_object
	held_object = null

	object.reparent(get_tree().current_scene, true)
	object.freeze = false
	object.global_position = hold_point.global_position
	object.linear_velocity = Vector3.ZERO
	object.angular_velocity = Vector3.ZERO

func update_interact_prompt() -> void:
	if held_object != null:
		interact_prompt.text = "E - Drop book"
		interact_prompt.visible = true
		return

	var query = PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position + -camera.global_transform.basis.z * 3.0
	)

	var result = get_world_3d().direct_space_state.intersect_ray(query)

	if result and result.collider is RigidBody3D and result.collider.is_in_group("pickupable"):
		interact_prompt.text = "E - Pick up book"
		interact_prompt.visible = true
	else:
		interact_prompt.visible = false

func update_held_object() -> void:
	if held_object == null:
		return

	wall_ray.add_exception(held_object)
	wall_ray.force_raycast_update()

	var target_position = hold_point.global_position

	if wall_ray.is_colliding():
		var collision_point = wall_ray.get_collision_point()
		var direction = (hold_point.global_position - camera.global_position).normalized()
		target_position = collision_point - direction * 0.3

	held_object.global_position = target_position

func respawn():
	global_position = spawn_position
	velocity = Vector3.ZERO

func _process(_delta):
	if GameData.pages_collected >=7:
		lecturn_arrow.visible = true
		update_lecturn_arrow()
	else:
		lecturn_arrow.visible = false

func update_lecturn_arrow():
	if not is_instance_valid(lecturn):
		return
	
	var direction = lecturn.global_position - global_position
	direction.y = 0
	
	var target_angle = atan2(direction.x, direction.z)
	var player_angle = global_rotation.y
	
	lecturn_arrow.rotation = wrapf(
		target_angle - player_angle,
		-PI,
		PI
	)

func hide_lectern_arrow():
	print("HIDING ARROW")
	$CanvasLayer/ArrowPivot.visible = false
func hide_lecturn_arrow():
	$CanvasLayer/ArrowPivot.visible = false

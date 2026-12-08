extends Node3D

signal book_opened

const PAGE_SCENE = preload("res://SCENES/paper.tscn")
@export var new_camera: Camera3D
@export var enemy: CharacterBody3D
@export var player: CharacterBody3D
@export var torch: Node3D
@export var lecturn_arrow: Node2D
@onready var cutscene_camera: Camera3D = $CutsceneCamera
@onready var interaction_area: Area3D = $InteractionArea
@onready var page_positions: Node3D = $PageSpawnPositions
@onready var page_target: Marker3D = $PageTarget
@onready var player_destination: Marker3D = $PlayerDestination

var player_nearby = false
var sequence_started = false
var sequence_finished = false

var spawned_pages: Array[Node3D] = []


func _ready():
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)


func _process(_delta):
	if not player_nearby:
		return

	if Input.is_action_just_pressed("Interact"):
		if not sequence_started and not sequence_finished:
			if GameData.pages_collected >= 7:
				start_page_sequence()
			else:
				print("You need more pages")
		elif sequence_finished:
			open_book()


func _on_body_entered(_body):
	player_nearby = true


func _on_body_exited(_body):
	player_nearby = false


func start_page_sequence():
	sequence_started = true
	if is_instance_valid(player):
		player.hide_lecturn_arrow()
	print("PAGE SEQUENCE STARTED")

	if is_instance_valid(player):
		print("PLAYER FOUND")
		player.hide_lectern_arrow()
	else:
		print("PLAYER NOT FOUND")
	if is_instance_valid(torch):
		torch.visible = false
	# Disable enemy movement
	if is_instance_valid(enemy):
		enemy.set_physics_process(false)
		enemy.set_process(false)
		enemy.velocity = Vector3.ZERO

	# Switch to cutscene camera
	cutscene_camera.make_current()

	# Immediately transport player
	if is_instance_valid(player):
		player.hide_lecturn_arrow()
		player.global_position = player_destination.global_position
		player.velocity = Vector3.ZERO

	print("The pages are appearing...")

	# Spawn seven pages
	for i in range(7):
		var page = PAGE_SCENE.instantiate() as Node3D

		add_child(page)

		var marker = page_positions.get_node("Page" + str(i + 1)) as Marker3D

		page.global_transform = marker.global_transform

		spawned_pages.append(page)

	# Wait for pages to hover
	await get_tree().create_timer(1.0).timeout

	# Fly pages into book one by one
	for page in spawned_pages:
		if not is_instance_valid(page):
			continue

		var tween = create_tween()

		tween.set_trans(Tween.TRANS_CUBIC)
		tween.set_ease(Tween.EASE_IN)

		tween.tween_property(
			page,
			"global_position",
			page_target.global_position,
			0.65
		)

		await tween.finished

		page.queue_free()

		await get_tree().create_timer(0.2).timeout

	# Remove enemy completely
	if is_instance_valid(enemy):
		enemy.queue_free()

	if is_instance_valid(new_camera):
		new_camera.make_current()
	if is_instance_valid(torch):
		torch.visible = true
	sequence_finished = true

	print("The player has been transported!")
	print("THE BOOK IS COMPLETE")
	print("The eighth book is unlocked!")


func open_book():
	print("Opening the eighth book...")
	get_tree().change_scene_to_file("res://SCENES/THE LAST EDITION UI.tscn")
	book_opened.emit()

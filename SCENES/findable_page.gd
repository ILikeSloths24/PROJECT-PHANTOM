extends Node3D

@onready var area: Area3D = $Area3D

var collected = false


func _ready():
	area.body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	if collected:
		return

	if body.is_in_group("player"):
		collected = true

		GameData.collect_page()

		queue_free()

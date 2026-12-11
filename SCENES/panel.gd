extends Panel

@onready var text_label: Label = $Label

var dialogue = [
	"Welcome to the library. A place where stories are kept, forgotten, and sometimes lost. Somewhere within these halls are seven missing pages. Find them all to unlock The Last Edition.(Press Enter to continue)",
	"But be careful. You are not the only one wandering these halls. Something else lurks within the library. It watches, it listens, and it doesn't take kindly to visitors. Keep your eyes open."
]

var current_group = 0
var typing = false


func _ready():
	visible = false


func start_dialogue():
	visible = true
	show_text()


func show_text():
	typing = true
	text_label.text = ""

	var message = dialogue[current_group]

	for i in range(message.length()):
		text_label.text += message[i]
		await get_tree().create_timer(0.07).timeout

	typing = false


func _input(event):
	if event.is_action_pressed("ui_accept"):
		if not visible:
			return

		if typing:
			text_label.text = dialogue[current_group]
			typing = false

		elif current_group < dialogue.size() - 1:
			current_group += 1
			show_text()

		else:
			visible = false

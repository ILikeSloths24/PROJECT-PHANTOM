extends Control

@onready var start_button: Button = $StartButton
@onready var settings_button: Button = $SettingsButton
@onready var help_button: Button = $HelpButton
@onready var quit_button: Button = $QuitButton


func _ready():
	setup_button(start_button, "START")
	setup_button(settings_button, "SETTINGS")
	setup_button(help_button, "HELP")
	setup_button(quit_button, "QUIT")
	start_button.pressed.connect(_on_start_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	help_button.pressed.connect(_on_help_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	
func setup_button(button: Button, button_text: String):
	button.text = button_text
	button.mouse_entered.connect(_on_button_hover.bind(button, button_text))
	button.mouse_exited.connect(_on_button_exit.bind(button, button_text))


func _on_button_hover(button: Button, button_text: String):
	button.text = ">>>" + button_text


func _on_button_exit(button: Button, button_text: String):
	button.text = button_text

func _on_start_button_pressed():
	get_tree().change_scene_to_file("res://SCENES/Library.tscn")

func _on_quit_button_pressed():
	get_tree().quit()

func _on_help_button_pressed():
	get_tree().change_scene_to_file("res://SCENES/help.tscn")

func _on_settings_button_pressed():
	get_tree().change_scene_to_file("res://SCENES/settings.tscn")

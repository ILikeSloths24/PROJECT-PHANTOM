extends Control

@onready var volume_slider: HSlider = $"VBoxContainer/Volume Slider"
@onready var sensitivity_slider: HSlider = $"VBoxContainer/Sensitivity Slider"
@onready var back_button: Button = $VBoxContainer/BackButton

func _ready():
	volume_slider.value_changed.connect(_on_volume_changed)
	back_button.pressed.connect(_on_back_pressed)
	sensitivity_slider.value = GameData.mouse_sensitivity
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	
func _on_volume_changed(value: float):
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
	
func _on_back_pressed():
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _on_sensitivity_changed(value: float):
	GameData.mouse_sensitivity = value
	print("SETTINGS: ",GameData.mouse_sensitivity)

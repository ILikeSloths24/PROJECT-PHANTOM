extends Label

func _process(_delta):
	text = "PAGES " + str(GameData.pages_collected) + "/7"

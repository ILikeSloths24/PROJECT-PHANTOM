extends Node

var pages_collected: int = 0
var total_pages: int = 7
var mouse_sensitivity: float = 0.003

func collect_page():
	if pages_collected < total_pages:
		pages_collected += 1

		print("PAGES ", pages_collected, "/", total_pages)


func reset_pages():
	pages_collected = 0
	

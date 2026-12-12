class_name Squig extends Node

static var squigdex := 1
static var wait_time := .1

func _ready() -> void:
	_process_r()

func _process_r() -> void:
	await get_tree().create_timer(wait_time).timeout
	if(squigdex == 1):
		squigdex = 0
	else:
		squigdex = 1
	_process_r()

class_name HitRect extends ColorRect

func _ready() -> void:
	var fadeout_tween := get_tree().create_tween()
	fadeout_tween.tween_property(self,"modulate:a", 0, .5)
	fadeout_tween.finished.connect(queue_free)

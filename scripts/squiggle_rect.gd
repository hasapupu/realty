class_name SquiggleRect extends TextureRect
@export var squig_sprites : Array[Texture2D]

func _process(delta: float) -> void:
	texture = squig_sprites[Squig.squigdex]

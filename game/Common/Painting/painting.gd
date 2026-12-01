extends Node3D

@export var image: CompressedTexture2D

func _ready() -> void:
	$Sprite3D.texture = image

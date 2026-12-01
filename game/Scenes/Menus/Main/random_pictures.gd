extends Sprite2D

@onready var pictures = [
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 14.43.43.png"),
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 16.18.51.png"),
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 16.20.27.png"),
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 16.21.02.png"),
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 16.22.33.png"),
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 16.23.20.png"),
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 16.23.31.png"),
	preload("res://Scenes/Menus/Main/Sprite/Bildschirmfoto 2026-12-01 um 16.23.50.png")
]

@export var target_size: Vector2 = Vector2(700, 700)

var last_pic = null

func _ready() -> void:
	change_pic()

func change_pic():
	var i = randi_range(0, len(pictures) - 1)
	while len(pictures) > 1 and i == last_pic:
		i = randi_range(0, len(pictures) - 1)

	last_pic = i
	texture = pictures[i]
	_fit_to_target()

func _fit_to_target() -> void:
	var tex_size: Vector2 = texture.get_size()
	scale = Vector2.ONE * max(target_size.x / tex_size.x, target_size.y / tex_size.y)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	print("pic changed")
	change_pic()
	$"../AnimationPlayer".play("fade")

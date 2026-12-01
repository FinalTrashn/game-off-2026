extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var animation_count = 0
var clicked = false

func _ready() -> void:
	$CanvasLayer2/ColorRect.visible = true

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	animation_count += 1
	
	if animation_count == 2:
		SceneLoader.go_to("res://Scenes/Menus/Main/main.tscn")


func _on_click_recognizer_pressed() -> void:
	if not clicked:
		clicked = true
		animation_player.play("new_animation_2")

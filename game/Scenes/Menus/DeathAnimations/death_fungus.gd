extends Control

var f5 = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	SceneLoader.go_to("res://Scenes/Menus/Main/main.tscn")

func _process(delta: float) -> void:
	if $Control/AnimatedSprite2D.frame == 5 and not f5:
		f5 = true
		$HeartBeat.play()
		$Dod.stop()

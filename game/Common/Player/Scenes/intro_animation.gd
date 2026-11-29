extends ColorRect

func _ready() -> void:
	visible = false

func play():
	visible = true
	get_tree().paused = true
	$AnimationPlayer.play("animation")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	var tw = get_tree().create_tween()
	tw.tween_property($".", "modulate", Color.TRANSPARENT,3.0)
	get_tree().paused = false
	$"../../../..".finish_intro()
	tw.finished.connect(
		func():
			visible = false)

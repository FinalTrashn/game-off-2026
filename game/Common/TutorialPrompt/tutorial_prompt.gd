extends Node3D

@export var text: String

func _ready() -> void:
	$Label3D.text = text.replace("\\n", "\n")


func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		var tw = get_tree().create_tween()
		tw.tween_property($Label3D, "modulate", Color.TRANSPARENT, 1.0)
		tw.finished.connect(func(): queue_free())

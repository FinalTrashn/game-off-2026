extends Node3D


func _on_chase_trigger_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		$Path3D/PathFollow3D/DumbMan.active = true

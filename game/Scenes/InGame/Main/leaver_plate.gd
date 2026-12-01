extends Area3D

@onready var button_prompt = $ButtonPrompt

var _player_here = false

func _ready() -> void:
	$Plate/LeaverBox.visible = false

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		_player_here = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		_player_here = false

#weil timing egal physics und ned normal process
## wie in entrence
func _physics_process(delta: float) -> void:
	if !button_prompt:
		return
	if _player_here:
		button_prompt.modulate = lerp(button_prompt.modulate, Color.WHITE, 0.2)
	else:
		button_prompt.modulate = lerp(button_prompt.modulate, Color.TRANSPARENT, 0.2)

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and _player_here:
		if %Player.get_node("Workers/InventoryManager").primary_item == "Leaver":
			%Player.del_prim_item()
			$Plate/LeaverBox.visible = true
			$Plate/AnimationPlayer.play("flip")
			$CollisionShape3D.disabled = true
			$"../../Cellar/StorageRoom Entrance".always_locked = false
			
		else:
			if !$AnimationPlayer.is_playing():
				$AnimationPlayer.play("shake")
			

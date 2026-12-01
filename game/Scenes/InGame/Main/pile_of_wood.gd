extends StaticBody3D

@onready var button_prompt = $ButtonPrompt

@export var item_needed: String
@export var use_sound: AudioStream

var _player_here = false

func _ready() -> void:
	$AnimationPlayer/use.stream = use_sound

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
	if event.is_action_pressed("interact") and _player_here:
		if %Player.get_node("Workers/InventoryManager").primary_item == item_needed:
			$Area3D.queue_free()
			button_prompt.queue_free()
			%Player.del_prim_item()
			
			$AnimationPlayer/use.play()
			
			# turn off this body's own collision right away
			set_deferred("collision_layer", 0)
			set_deferred("collision_mask", 0)
			for shape in find_children("*", "CollisionShape3D", true, false):
				shape.set_deferred("disabled", true)
				
			var targets: Array[GeometryInstance3D] = []
			for c in get_children():
				if c is MeshInstance3D or c is Sprite3D:
					targets.append(c)
					
			if targets.is_empty():
				push_error(name, " had the error that it didnt find a mesh or sprite")
				return
				
			if not %LayerController.currently_on_background_layer:
				%LayerController.currently_colliding_with_wall = false
				
			var tw := create_tween()
			tw.set_parallel(true)
			for t in targets:
				tw.tween_property(t, "transparency", 1.0, 2)
			tw.chain().tween_callback(queue_free)
		else:
			if !$AnimationPlayer.is_playing():
				$AnimationPlayer.play("shake")

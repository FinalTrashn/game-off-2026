extends Node3D

var intro_active = true

func _ready() -> void:
	%Items.position = Vector3(0,100,-0.5) #"hides" them
	$Player/CanvasLayer/Ui/SanityFill.visible = false
	
	$"Rooms/Waiting Room/CR Entrance".always_locked = true
	$"Rooms/Waiting Room/Dining Entrance".always_locked = true
	$"Rooms/Lab/Surgory Entrance2".always_locked = true
	
	if SaveManager.get_value("skip_intro") == "true":
		finish_intro()

func finish_intro():
	%Items.position = Vector3(0,0,-0.5)
	$"Rooms/Entrance Room/TutorialPrompt2".position.y = 0.716
	
	$"Rooms/Waiting Room/CR Entrance".always_locked = false
	$"Rooms/Waiting Room/Dining Entrance".always_locked = false
	$"Rooms/Lab/Surgory Entrance2".always_locked = false
	
	%RoomController._reset_rooms_visibility()
	%RoomController.show_room("Entrance Room")
	
	$Player/CanvasLayer/Ui/SanityFill.visible = true
	
	#if intro skip
	%Player.room_changed.emit("Entrance Room")
	
	var new_pos = $"Rooms/Entrance Room/MainEntrance".global_position
	var on_background = new_pos.z < -%LayerController.background_z_offset
	%LayerController.set_currently_on_background_layer(on_background)
	var z_pos = 0 if not on_background else -%LayerController.background_z_offset
	%Player.global_position = Vector3(new_pos.x, new_pos.y, z_pos)
	
	%Player.get_node("Sprite").render_priority = -2 if on_background else 0
	
	%Player.insanity_changed.emit(false)
	$Controller/SanityController.insanity_ratio = 1.0
	
	#delets shrooms when skiping intro
	if $Rooms/Lab/Shrooms:
		$Rooms/Lab/Shrooms.queue_free()
	
	SaveManager.set_value("intro_finished", "true")
	
	if not SaveManager.has_key("skip_intro"):
		SaveManager.set_value("skip_intro", "true")

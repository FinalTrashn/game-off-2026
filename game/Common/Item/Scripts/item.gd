extends Area3D

const TARGET_SIZE := 1.0
const FALLBACK_SPRITE := "res://Common/Item/Sprites/Types/test.png"

var player = null

func _ready() -> void:
	update_gui()
	update_sprite()

func update_sprite() -> void:
	var tex: Texture2D = ItemSource.get_item_sprite_from_name(name)
	if tex == null:
		tex = load(FALLBACK_SPRITE)

	$Sprite3D.texture = tex

	var longest_side := maxf(tex.get_width(), tex.get_height())
	$Sprite3D.pixel_size = TARGET_SIZE / longest_side

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		$ButtonPrompt.visible = true
		player = body

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		$ButtonPrompt.visible = false
		player = null

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and player:
		player.get_node("Workers/InventoryManager").hold_item_prim(name)
		queue_free()

func set_item_name(new_name: String) -> void:
	name = new_name
	update_gui()
	update_sprite() # refresh the sprite too, in case this is called after _ready

func update_gui() -> void:
	$ButtonPrompt.visible = false
	$ButtonPrompt/Label3D.text = "Pickup " + str(name)

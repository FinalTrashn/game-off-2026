extends Area3D

const TARGET_SIZE := 1.0

var _player_in = false
@onready var player = %Player

@export var _holding_item = ""

signal holding_changed(item: String)

func _ready() -> void:
	get_tree().create_timer(0.5).timeout.connect(_updateGui)#because otherwise the signals arent connected yet
	

func _physics_process(delta: float) -> void:
	if _player_in:
		$ButtonPrompt.modulate = lerp($ButtonPrompt.modulate, Color.WHITE, 0.2)
	else:
		$ButtonPrompt.modulate = lerp($ButtonPrompt.modulate, Color.TRANSPARENT, 0.2)

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		_player_in = true

func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		_player_in = false

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and _player_in:
		if _holding_item:
			player.set_prim_item(_holding_item)
			_holding_item = ""
		else:
			_holding_item = player.get_prim_item()
			player.del_prim_item()
		_updateGui()

func _updateGui() -> void:
	holding_changed.emit(_holding_item)
	_updateSprite()

func _updateSprite() -> void:
	var tex: Texture2D = null
	if _holding_item:
		tex = ItemSource.get_item_sprite_from_name(_holding_item)

	$Item.texture = tex
	if tex == null:
		return # empty slot (or unknown item), nothing to scale

	var longest_side := maxf(tex.get_width(), tex.get_height())
	$Item.pixel_size = TARGET_SIZE / longest_side

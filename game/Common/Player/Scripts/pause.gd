extends PanelContainer

func _ready() -> void:
	visible = get_tree().paused
	$Settings.close.connect(_hide_self)

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause"):
		_hide_self()

func _hide_self():
	get_tree().paused = not get_tree().paused
	visible = get_tree().paused

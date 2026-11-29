extends Control

func _ready() -> void:
	if SaveManager.get_value("intro_finished") == "true":
		visible = true
		if SaveManager.get_value("skip_intro") == "true":
			$CheckButton.button_pressed = true
	else:
		visible = false

func _on_check_button_toggled(toggled_on: bool) -> void:
	SaveManager.set_value("skip_intro", str(toggled_on))

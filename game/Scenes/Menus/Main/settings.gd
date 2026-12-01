extends PanelContainer

const DEFAULT_VOLUME := 0.5
const DB_OFFSET := 0.0

@onready var sound_slider = $MarginContainer/VBoxContainer/Volume/Sound/HSlider
@onready var music_slider = $MarginContainer/VBoxContainer/Volume/Music/HSlider
@onready var master_slider = $MarginContainer/VBoxContainer/Volume/Everything/HSlider
@onready var ambient_slider = $"MarginContainer/VBoxContainer/Volume/Ambient Sounds/HSlider"

@onready var sound_bus_id = AudioServer.get_bus_index("Sounds")
@onready var music_bus_id = AudioServer.get_bus_index("Music")
@onready var master_bus_id = AudioServer.get_bus_index("Master")
@onready var ambient_bus_id = AudioServer.get_bus_index("Ambiance")

signal close

var last_sound_val := 0.0

func _ready() -> void:
	sound_slider.set_value_no_signal(_bus_to_slider(sound_bus_id))
	music_slider.set_value_no_signal(_bus_to_slider(music_bus_id))
	master_slider.set_value_no_signal(_bus_to_slider(master_bus_id))
	ambient_slider.set_value_no_signal(_bus_to_slider(ambient_bus_id))
	last_sound_val = sound_slider.value

func _slider_to_db(value: float) -> float:
	return linear_to_db(value) + DB_OFFSET

func _bus_to_slider(bus_id: int) -> float:
	return clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_id) - DB_OFFSET), 0.0, 1.0)

func _apply_volume(bus_id: int, save_key: String, slider: HSlider) -> void:
	AudioServer.set_bus_volume_db(bus_id, _slider_to_db(slider.value))
	SaveManager.set_value(save_key, str(slider.value))

func _on_sound_slider_value_changed(value: float) -> void:
	_apply_volume(sound_bus_id, "sound-volume", sound_slider)
	if abs(last_sound_val - sound_slider.value) > 0.2:
		$MarginContainer/VBoxContainer/Volume/Sound/TestSound.play()
		last_sound_val = sound_slider.value

func _on_mmusic_slider_value_changed(value: float) -> void:
	_apply_volume(music_bus_id, "music-volume", music_slider)

func _on_every_slider_value_changed(value: float) -> void:
	_apply_volume(master_bus_id, "master-volume", master_slider)

func _on_ambient_sounds_value_changed(value: float) -> void:
	_apply_volume(ambient_bus_id, "ambient-volume", ambient_slider)

func _on_volume_reset_pressed() -> void:
	last_sound_val = DEFAULT_VOLUME
	sound_slider.value = DEFAULT_VOLUME
	music_slider.value = DEFAULT_VOLUME
	master_slider.value = DEFAULT_VOLUME
	ambient_slider.value = DEFAULT_VOLUME


func _on_close_pressed() -> void:
	close.emit()


func _on_window_mode_item_selected(index: int) -> void:
	print(index)
	match index:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		2:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
			DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)

extends Node

const SAVE_PATH := "user://save.json"
const DEFAULT_VOLUME := 0.5
const DEFAULT_WINDOW_MODE := 0
const DB_OFFSET := 0.0

@export var auto_save := true

@onready var sound_bus_id = AudioServer.get_bus_index("Sounds")
@onready var music_bus_id = AudioServer.get_bus_index("Music")
@onready var master_bus_id = AudioServer.get_bus_index("Master")
@onready var ambient_bus_id = AudioServer.get_bus_index("Ambiance")

var _data: Dictionary = {}

func _ready() -> void:
	load_data()
	_set_sound_at_beginning()
	apply_window_mode.call_deferred(get_window_mode())

func set_value(key: String, value: String) -> void:
	_data[key] = value
	if auto_save:
		save_data()

func get_value(key: String, default: String = "") -> String:
	return str(_data.get(key, default))

func has_key(key: String) -> bool:
	return _data.has(key)

func delete_key(key: String) -> void:
	if _data.erase(key) and auto_save:
		save_data()

func clear_all() -> void:
	_data.clear()
	save_data()

func save_data() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: could not open %s for writing (error %d)" % [SAVE_PATH, FileAccess.get_open_error()])
		return
	file.store_string(JSON.stringify(_data, "\t"))

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("SaveManager: could not open %s for reading (error %d)" % [SAVE_PATH, FileAccess.get_open_error()])
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_data = parsed
	else:
		push_warning("SaveManager: save file was invalid, starting fresh.")
		_data = {}

func get_window_mode() -> int:
	return clampi(int(get_value("window-mode", str(DEFAULT_WINDOW_MODE))), 0, 2)

func set_window_mode(index: int) -> void:
	set_value("window-mode", str(index))
	apply_window_mode(index)

func apply_window_mode(index: int) -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

	match index:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		2:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)

func _slider_to_db(value: float) -> float:
	return linear_to_db(value) + DB_OFFSET

func _get_volume(key: String) -> float:
	if has_key(key):
		return clampf(float(get_value(key)), 0.0, 1.0)
	return DEFAULT_VOLUME

func _set_sound_at_beginning() -> void:
	var buses := {
		"sound-volume": sound_bus_id,
		"music-volume": music_bus_id,
		"master-volume": master_bus_id,
		"ambient-volume": ambient_bus_id,
	}
	for key in buses:
		var bus_id: int = buses[key]
		if bus_id == -1:
			push_warning("SaveManager: bus for '%s' not found, check the bus name." % key)
			continue
		AudioServer.set_bus_volume_db(bus_id, _slider_to_db(_get_volume(key)))

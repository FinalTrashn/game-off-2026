extends Node3D

const item = preload("res://Common/Item/Scenes/item.tscn")

@export var blocked_items: Array[String] = []

var has_item := false
var _i_name = ""

func allows_item(item_name: String) -> bool:
	return not blocked_items.has(item_name)

func spawn_item(item_name: String) -> void:
	_i_name = item_name
	if has_item:
		push_error("Spawner %s was given a second item" % name)
		return
	if not allows_item(item_name):
		push_error("Spawner %s is blocked from holding %s" % [name, item_name])
		return
	has_item = true

	print(_i_name, " spawn in ", get_parent().name)

	var new_item = item.instantiate()
	new_item.set_item_name(item_name)
	
	# SceneLoader swaps scenes atomically, so current_scene is already the new
	# scene by the time any _ready() in it runs.
	get_tree().current_scene.get_node("Items").add_child(new_item)
	new_item.global_position.x = global_position.x
	if global_position.z >= -1:#is in front
		new_item.global_position.z = 0
	else:
		new_item.global_position.z = -2

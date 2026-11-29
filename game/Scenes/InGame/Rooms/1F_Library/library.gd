extends Node3D

var right_choice = [false, false, false]

func _ready() -> void:
	$"Red Shelf".holding_changed.connect(_updated_red_shelf)
	$"Green Shelf".holding_changed.connect(_updated_green_shelf)
	$"Blue Shelf".holding_changed.connect(_updated_blue_shelf)

func _updated_red_shelf(item_name: String):
	right_choice[0] = (item_name == "Red Book")
	_check_right_choice()

func _updated_green_shelf(item_name: String):
	right_choice[1] = (item_name == "Green Book")
	_check_right_choice()

func _updated_blue_shelf(item_name: String):
	right_choice[2] = (item_name == "Blue Book")
	_check_right_choice()

func _check_right_choice():
	print(right_choice)
	if not right_choice.has(false):
		var tw = get_tree().create_tween()
		tw.tween_property($"../../Items/Music Room Key", "position", Vector3(332.419,0.0,0.0),1.0)
		$"../../Items/Music Room Key/848700Al3xKSfxKeysJiggle03".play()
